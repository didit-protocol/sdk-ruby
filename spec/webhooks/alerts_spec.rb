# frozen_string_literal: true

require_relative "webhooks_helper"

module WebhookSpecs
  RSpec.describe "Didit::Webhooks.verify_alert" do
    include WebhookSpecs
    extend WebhookSpecs

    # Didit sends compact JSON with sorted keys and signs "<X-Timestamp>.<raw body>".
    def alert_body(payload)
      JSON.generate(payload.sort.to_h)
    end

    def alert_headers(body, timestamp: NOW, secret: SECRET)
      { "X-Timestamp" => timestamp.to_s, "X-Signature-V2" => sign(secret, "#{timestamp}.#{body}") }
    end

    def verify_alert(body, headers, secret = SECRET, now: NOW, **options)
      Didit::Webhooks.verify_alert(body, headers, secret, now: now, **options)
    end

    def rejected(reason)
      raise_error(verification_error(reason))
    end

    # The temporary exemption of the synced-spec test: only a spec with no part of the alert
    # family, fetched before the deadline for mintlify-docs #942 to arrive. A later spec without
    # alerts has lost them.
    def pre_alert_spec?(alerts, schemas, fetched_at)
      alerts.empty? && schemas.empty? && Time.iso8601(fetched_at) < Time.utc(2026, 12, 22)
    end

    let(:example) { ALERT_EXAMPLES.fetch("alert.verification.in_review") }
    let(:body) { alert_body(example) }
    let(:headers) { alert_headers(body) }

    describe "the published examples" do
      it "cover the 12 alert types the SDK types" do
        expect(ALERT_EXAMPLES.keys).to match_array(Didit::Webhooks::ALERT_CLASSES.keys)
        expect(Didit::Webhooks::ALERT_CLASSES.size).to eq(12)
      end

      ALERT_EXAMPLES.each do |type, payload|
        it "#{type} verifies and parses into #{Didit::Webhooks::ALERT_CLASSES[type]}" do
          raw = alert_body(payload)
          alert = verify_alert(raw, alert_headers(raw))
          expect(alert).to be_a(Didit::Webhooks::ALERT_CLASSES.fetch(type))
          expect(alert).to have_attributes(webhook_type: type, alert_id: payload["alert_id"],
                                           created_at: payload["created_at"], severity: payload["severity"],
                                           title: payload["title"], subtitle: payload["subtitle"], url: payload["url"])
          expect(alert.organization).to have_attributes(id: payload["organization"]["id"],
                                                        name: payload["organization"]["name"])
          expect(alert.data).to have_attributes(event: payload["data"]["event"], label: payload["data"]["label"],
                                                value: payload["data"]["value"])
          expect(JSON.parse(alert.to_json)).to eq(payload)
        end
      end

      it "types the autorefill data" do
        raw = alert_body(ALERT_EXAMPLES.fetch("alert.billing.autorefill_failed"))
        alert = verify_alert(raw, alert_headers(raw))
        expect(alert.data).to be_a(Didit::Webhooks::BillingAutorefillFailedAlertData)
        expect(alert.data.paused).to be(true)
      end

      it "types the service status data" do
        raw = alert_body(ALERT_EXAMPLES.fetch("alert.service.recovered"))
        alert = verify_alert(raw, alert_headers(raw))
        expect(alert).to be_a(Didit::Webhooks::ServiceRecoveredAlert)
        expect(alert.data).to be_a(Didit::Webhooks::ServiceStatusAlertData)
        expect(alert.data).to have_attributes(status: "recovered", started_at: an_instance_of(Time),
                                              resolved_at: an_instance_of(Time),
                                              duration_minutes: an_instance_of(Integer))

        raw = alert_body(ALERT_EXAMPLES.fetch("alert.service.degraded"))
        degraded = verify_alert(raw, alert_headers(raw))
        expect(degraded.data).to have_attributes(status: "degraded", resolved_at: nil, duration_minutes: nil)
      end

      it "exempts only a spec without any alert that was fetched before 2026-12-22" do
        expect(pre_alert_spec?({}, [], "2026-12-21T23:59:59Z")).to be(true)
        expect(pre_alert_spec?({}, [], "2026-12-22T00:00:00Z")).to be(false)
        expect(pre_alert_spec?({ "alert.test" => {} }, [], "2026-12-08T00:00:00Z")).to be(false)
        expect(pre_alert_spec?({}, ["AlertData"], "2026-12-08T00:00:00Z")).to be(false)
      end

      # Skipped only for a pre_alert_spec?. Otherwise all 12 types must be in the spec, and each
      # synced example (whatever its wording) must verify and parse into its class.
      it "verifies every alert example of the synced spec once it carries the alert family" do
        spec, source = %w[verification SOURCE].map do |name|
          JSON.parse(File.read(File.expand_path("../../openapi/#{name}.json", __dir__), encoding: "UTF-8"))
        end
        alerts = (spec["x-webhooks"] || {}).select { |type, _| type.start_with?("alert.") }
        schemas = (spec.dig("components", "schemas") || {}).keys.grep(/\AAlert/)
        fetched_at = source.fetch("verification.json").fetch("fetched_at")
        skip "openapi/verification.json has no alert webhooks yet" if pre_alert_spec?(alerts, schemas, fetched_at)

        expect(alerts.keys).to match_array(Didit::Webhooks::ALERT_CLASSES.keys)
        alerts.each do |type, item|
          payload = item.dig("post", "requestBody", "content", "application/json", "example")
          expect(payload).to be_a(Hash), "#{type} has no example"
          raw = alert_body(payload)
          expect(verify_alert(raw, alert_headers(raw))).to be_a(Didit::Webhooks::ALERT_CLASSES.fetch(type))
        end
      end
    end

    describe "the signature" do
      it "matches a known answer for X-Timestamp, a period and the raw body" do
        raw = '{"alert_id":"alt_0000000000000001","webhook_type":"alert.test"}'
        known = "a0abb1f3d24a6fd419ffb20dd274890b08c9ecfd0a7e6087fe6270f721cb677a" # Python hmac, independently
        alert = verify_alert(raw, { "X-Timestamp" => NOW.to_s, "X-Signature-V2" => known })
        expect(alert).to be_a(Didit::Webhooks::TestAlert)
      end

      it "covers the raw bytes, not the parsed JSON" do
        pretty = JSON.pretty_generate(example)
        expect(verify_alert(pretty, alert_headers(pretty))).to be_a(Didit::Webhooks::VerificationInReviewAlert)
        expect { verify_alert(pretty, headers) }.to rejected(:invalid_signature)
        unicode = alert_body(example.merge("title" => "Vérification en révision"))
        expect(verify_alert(unicode.b, alert_headers(unicode)).title).to eq("Vérification en révision")
      end

      it "rejects any changed byte of the body" do
        expect { verify_alert(body.sub("#1042", "#1043"), headers) }.to rejected(:invalid_signature)
        expect { verify_alert("#{body} ", headers) }.to rejected(:invalid_signature)
      end

      it "rejects another secret, the secret without whsec_, and a forged signature" do
        expect { verify_alert(body, headers, PREVIOUS) }.to rejected(:invalid_signature)
        expect { verify_alert(body, headers, SECRET.delete_prefix("whsec_")) }.to rejected(:invalid_signature)
        expect { verify_alert(body, headers.merge("X-Signature-V2" => "0" * 64)) }.to rejected(:invalid_signature)
        expect { verify_alert(body, headers.merge("X-Signature-V2" => headers["X-Signature-V2"].upcase)) }
          .to rejected(:invalid_signature)
      end

      it "rejects a signature made for another timestamp" do
        moved = headers.merge("X-Timestamp" => (NOW + 1).to_s)
        expect { verify_alert(body, moved) }.to rejected(:invalid_signature)
      end

      it "rejects a verification webhook signature (canonical JSON, no timestamp)" do
        canonical = sign(SECRET, Didit::Webhooks.canonical_json(JSON.parse(body)))
        expect { verify_alert(body, headers.merge("X-Signature-V2" => canonical)) }.to rejected(:invalid_signature)
        expect { verify_alert(body, headers.merge("X-Signature-V2" => sign(SECRET, body))) }
          .to rejected(:invalid_signature)
      end

      it "accepts any of several secrets" do
        expect(verify_alert(body, headers, [PREVIOUS, SECRET])).to be_a(Didit::Webhooks::Alert)
      end

      it "checks X-Signature-V2 exactly as received: one lowercase hex value, never trimmed or split" do
        good = headers["X-Signature-V2"]
        [" #{good}", "#{good} ", "#{good}\n", "#{"f" * 64}, #{good}", "#{good},#{good}", good[0, 63], "#{good}0",
         "sha256=#{good}", [good, good], [good, "f" * 64], 42].each do |value|
          expect { verify_alert(body, headers.merge("X-Signature-V2" => value)) }.to rejected(:invalid_signature)
        end
        expect(verify_alert(body, headers.merge("X-Signature-V2" => [good]))).to be_a(Didit::Webhooks::Alert)
      end

      it "rejects X-Timestamp and X-Signature-V2 values that are broken UTF-8 or not ASCII-compatible" do
        broken = [(+"\xFF").force_encoding(Encoding::UTF_8), (+"\xFF\xFE").force_encoding(Encoding::UTF_8)]
        utf16 = [NOW.to_s.encode(Encoding::UTF_16BE), headers["X-Signature-V2"].encode(Encoding::UTF_16BE)]
        [broken.first, utf16.first].each do |value|
          expect { verify_alert(body, headers.merge("X-Timestamp" => value)) }.to rejected(:missing_timestamp)
        end
        [broken.last, utf16.last].each do |value|
          expect { verify_alert(body, headers.merge("X-Signature-V2" => value)) }.to rejected(:invalid_signature)
        end
      end

      it "rejects a repeated X-Signature-V2, also sent under two spellings" do
        pairs = [*headers, ["x-signature-v2", headers["X-Signature-V2"]]]
        expect { verify_alert(body, pairs) }.to rejected(:invalid_signature)
      end

      it "counts an empty repeated signature under its Rack name" do
        pairs = [*headers, ["HTTP_X_SIGNATURE_V2", ""]]
        expect { verify_alert(body, pairs) }.to rejected(:invalid_signature)
      end

      it "checks the headers before it reads the body" do
        expect { verify_alert(nil, headers.merge("X-Signature-V2" => "f" * 63)) }.to rejected(:invalid_signature)
        expect { verify_alert(nil, headers.slice("X-Timestamp")) }.to rejected(:missing_signature)
        expect { verify_alert(nil, headers, now: NOW + 301) }.to rejected(:timestamp_out_of_tolerance)
      end

      it "reads headers in any case, from a Rack env too" do
        env = { "HTTP_X_TIMESTAMP" => headers["X-Timestamp"], "HTTP_X_SIGNATURE_V2" => headers["X-Signature-V2"] }
        expect(verify_alert(body, env)).to be_a(Didit::Webhooks::VerificationInReviewAlert)
        expect(verify_alert(body, headers.transform_keys(&:downcase))).to be_a(Didit::Webhooks::Alert)
      end

      it "is missing_signature without X-Signature-V2, also when only verification headers come" do
        expect { verify_alert(body, headers.slice("X-Timestamp")) }.to rejected(:missing_signature)
        expect { verify_alert(body, headers.merge("X-Signature-V2" => "")) }.to rejected(:missing_signature)
        only_v1 = headers.slice("X-Timestamp").merge("X-Signature" => sign(SECRET, body))
        expect { verify_alert(body, only_v1) }.to rejected(:missing_signature)
      end
    end

    describe "the timestamp" do
      it "accepts the edges of the tolerance" do
        expect(verify_alert(body, headers, now: NOW + 300)).to be_a(Didit::Webhooks::Alert)
        expect(verify_alert(body, headers, now: NOW - 300)).to be_a(Didit::Webhooks::Alert)
        expect(verify_alert(body, headers, now: NOW + 1000, tolerance: 1000)).to be_a(Didit::Webhooks::Alert)
      end

      it "rejects a stale or future timestamp before checking anything else" do
        expect { verify_alert(body, headers, now: NOW + 301) }.to rejected(:timestamp_out_of_tolerance)
        expect { verify_alert(body, headers, now: NOW - 301) }.to rejected(:timestamp_out_of_tolerance)
        forged = headers.merge("X-Signature-V2" => "0" * 64)
        expect { verify_alert("not json", forged, now: NOW + 301) }.to rejected(:timestamp_out_of_tolerance)
        huge = "9" * 20
        expect { verify_alert(body, alert_headers(body, timestamp: huge)) }.to rejected(:timestamp_out_of_tolerance)
      end

      it "checks the timestamp before the signature, even a malformed one" do
        stale = headers.merge("X-Signature-V2" => "not hex")
        expect { verify_alert(body, stale, now: NOW + 301) }.to rejected(:timestamp_out_of_tolerance)
        missing = { "X-Signature-V2" => "not hex" }
        expect { verify_alert(body, missing) }.to rejected(:missing_timestamp)
      end

      it "uses the clock by default" do
        fresh = alert_headers(body, timestamp: Time.now.to_i)
        expect(Didit::Webhooks.verify_alert(body, fresh, SECRET)).to be_a(Didit::Webhooks::Alert)
        expect { Didit::Webhooks.verify_alert(body, headers, SECRET) }.to rejected(:timestamp_out_of_tolerance)
      end

      it "is missing_timestamp when X-Timestamp is absent, repeated or not unix seconds as received" do
        expect { verify_alert(body, headers.slice("X-Signature-V2")) }.to rejected(:missing_timestamp)
        ["", "abc", "-#{NOW}", "+#{NOW}", "#{NOW}.5", "1e9", " #{NOW}", "#{NOW} ", "#{NOW}\n", "#{NOW},#{NOW}",
         "1" * 21, "\u0661\u0662", [NOW.to_s, NOW.to_s], NOW, [NOW], 1.5].each do |value|
          expect { verify_alert(body, headers.merge("X-Timestamp" => value)) }.to rejected(:missing_timestamp)
        end
      end
    end

    describe "the body" do
      it "is parsed only after the signature matches" do
        expect { verify_alert("not json", headers) }.to rejected(:invalid_signature)
      end

      it "parses the bytes it verified, even when the caller's buffer changes meanwhile" do
        buffer = body.dup
        allow(OpenSSL).to receive(:fixed_length_secure_compare).and_wrap_original do |compare, *digests|
          compare.call(*digests).tap { buffer.replace(body.sub("#1042", "#9999")) }
        end
        alert = verify_alert(buffer, headers)
        expect(buffer).to include("#9999")
        expect(JSON.parse(alert.to_json)).to eq(JSON.parse(body))
      end

      it "is invalid_payload when a signed body is not a JSON object or not a String" do
        ["not json", "[1,2]", "\xFF".b].each do |raw|
          expect { verify_alert(raw, alert_headers(raw)) }.to rejected(:invalid_payload)
        end
        expect { verify_alert(nil, headers) }.to rejected(:invalid_payload)
      end

      %w[UTF-16LE UTF-16BE UTF-32LE UTF-32BE].each do |encoding|
        it "rejects a signed #{encoding} JSON object" do
          raw = '{"webhook_type":"alert.test"}'.encode(encoding).b
          expect { verify_alert(raw, alert_headers(raw)) }.to rejected(:invalid_payload)
        end
      end

      it "rejects invalid UTF-8 inside a signed JSON string" do
        raw = %({"webhook_type":"alert.test","title":"\xFF"}).b
        expect { verify_alert(raw, alert_headers(raw)) }.to rejected(:invalid_payload)
      end

      it "is invalid_payload when a signed object has no string webhook_type" do
        [example.except("webhook_type"), example.merge("webhook_type" => nil),
         example.merge("webhook_type" => 1)].each do |payload|
          raw = alert_body(payload)
          expect { verify_alert(raw, alert_headers(raw)) }.to rejected(:invalid_payload)
        end
      end
    end

    describe "forward compatibility" do
      it "returns an UnknownAlert, still readable, for an alert type the SDK does not know" do
        payload = example.merge("webhook_type" => "alert.something.new", "data" => { "event" => "new", "x" => 1 })
        raw = alert_body(payload)
        alert = verify_alert(raw, alert_headers(raw))
        expect(alert).to be_a(Didit::Webhooks::UnknownAlert)
        expect(alert).to have_attributes(webhook_type: "alert.something.new", alert_id: example["alert_id"])
        expect(alert.data).to have_attributes(event: "new")
        expect(alert.data[:x]).to eq(1)
      end

      it "keeps a null or missing data, organization or severity outside the enum readable" do
        payload = example.merge("data" => nil, "severity" => "urgent").except("organization")
        raw = alert_body(payload)
        alert = verify_alert(raw, alert_headers(raw))
        expect(alert).to have_attributes(data: nil, organization: nil, severity: "urgent")
        raw = alert_body(ALERT_EXAMPLES.fetch("alert.billing.autorefill_failed").merge("data" => nil))
        expect(verify_alert(raw, alert_headers(raw)).data&.paused).to be_nil
      end

      it "keeps data and envelope keys it does not know" do
        payload = example.merge("priority" => "p1", "data" => example["data"].merge("region" => "eu"))
        raw = alert_body(payload)
        alert = verify_alert(raw, alert_headers(raw))
        expect(alert).to be_a(Didit::Webhooks::VerificationInReviewAlert)
        expect(alert[:priority]).to eq("p1")
        expect(alert.data[:region]).to eq("eu")
        expect(JSON.parse(alert.to_json)).to eq(payload)
      end

      it "pattern matches on the alert class and its fields" do
        raw = alert_body(ALERT_EXAMPLES.fetch("alert.billing.autorefill_failed"))
        matched =
          case verify_alert(raw, alert_headers(raw))
          in Didit::Webhooks::BillingAutorefillFailedAlert(data: { paused: true })
            :paused
          else
            :other
          end
        expect(matched).to eq(:paused)
      end
    end

    describe "configuration" do
      it "raises ConfigurationError for a missing secret, a negative tolerance or unreadable headers" do
        expect { verify_alert(body, headers, nil) }.to raise_error(Didit::ConfigurationError)
        expect { verify_alert(body, headers, "") }.to raise_error(Didit::ConfigurationError)
        expect { verify_alert(body, headers, tolerance: -1) }.to raise_error(Didit::ConfigurationError)
        expect { verify_alert(body, 42) }.to raise_error(Didit::ConfigurationError)
      end

      it "is on client.webhooks too, without an API key or a request" do
        client = Didit::Client.new
        expect(client.webhooks.verify_alert(body, headers, SECRET, now: NOW))
          .to be_a(Didit::Webhooks::VerificationInReviewAlert)
      end
    end
  end
end
