# frozen_string_literal: true

require_relative "property_helper"

# Formal invariants for forward-compatible deserialization and leak-free error handling.
RSpec.describe "Error and deserialization invariants" do
  include InvariantHelpers

  let(:api_key) { "sk_live_super_secret_key_9876543210" }
  let(:account_token) { "eyJ_secret_account_token_abcdef123456" }

  describe "Invariant E1: forward-compatible deserialization under arbitrary unknown fields and types" do
    it "never crashes on 150 randomized payloads with unknown fields and unexpected scalar shapes" do
      rng = Random.new(13_540)
      150.times do
        unknown_key = "future_field_#{rng.rand(10_000)}"
        unknown_val = random_json_value(rng, max_depth: 3)
        raw_hash = random_json_hash(rng, max_depth: 2, max_keys: 5)
        raw_hash[unknown_key] = unknown_val
        raw_hash["status"] = random_json_scalar(rng)
        raw_hash["created_at"] = random_json_scalar(rng)

        decision = Didit::Types::SessionDecision.new(raw_hash)
        expect(decision[unknown_key]).to eq(unknown_val)
        expect(decision.key?(unknown_key)).to be(true)
        expect { decision.status }.not_to raise_error
        expect { decision.created_at }.not_to raise_error
        expect { decision.to_h }.not_to raise_error
        expect { decision.to_json }.not_to raise_error
        expect { decision.deconstruct_keys(nil) }.not_to raise_error

        event_payload = raw_hash.merge("webhook_type" => "future.unknown.event.#{rng.rand(100)}")
        event = Didit::Webhooks.parse_event(event_payload)
        expect(event).to be_a(Didit::Webhooks::UnknownEvent)
        expect(event[unknown_key]).to eq(unknown_val)
        expect(event.body_authenticated?).to be(false)
      end
    end
  end

  describe "Invariant E2: malformed/truncated error bodies always yield typed SDK errors without leaking secrets" do
    def malformed_error_body(index, rng)
      case index % 7
      when 0 then "{\"detail\":\"bad #{api_key}\""
      when 1 then "\xFF\xFE#{api_key}\x80#{account_token}".b
      when 2 then ("[" * 150) + api_key + ("]" * 150)
      when 3 then "<html><body>Error #{api_key} #{account_token}</body></html>"
      when 4 then JSON.generate({ "detail" => "err #{api_key}", api_key => account_token })
      when 5 then JSON.generate(["err #{api_key}", "tok #{account_token}"])
      else random_string(rng, max_len: 40) + api_key
      end
    end

    it "always produces the right APIStatusError subclass and redacts secrets across 150 randomized bodies" do
      rng = Random.new(13_541)
      statuses = [302, 400, 401, 403, 404, 408, 409, 418, 422, 429, 500, 502, 503, 504]
      expected_class = {
        400 => Didit::BadRequestError, 401 => Didit::AuthenticationError,
        403 => Didit::PermissionDeniedError, 404 => Didit::NotFoundError,
        409 => Didit::ConflictError, 422 => Didit::UnprocessableEntityError,
        429 => Didit::RateLimitError
      }

      150.times do |i|
        status = statuses[i % statuses.size]
        headers = { "x-request-id" => "req-#{api_key}-#{i}", "x-echo" => account_token }
        error = Didit::Internal::Errors.status_error(
          status: status, headers: headers, raw_body: malformed_error_body(i, rng), redact: [api_key, account_token]
        )

        klass = expected_class.fetch(status) { status >= 500 ? Didit::InternalServerError : Didit::APIStatusError }
        expect(error).to be_a(klass)
        expect(error.status).to eq(status)
        expect(error.message).not_to include(api_key, account_token)
        expect(error.request_id.to_s).not_to include(api_key, account_token)
        expect(error.headers.values.join).not_to include(api_key, account_token)
        expect(error.body.inspect).not_to include(api_key, account_token)
      end
    end

    it "never leaks secrets from 2xx non-JSON responses in body, Content-Type, headers, X-Request-Id, or debug logs" do
      lines = []
      logger = Object.new
      logger.define_singleton_method(:debug) { |_progname = nil, &blk| lines << blk.call }
      client = Didit::Client.new(api_key: api_key, max_retries: 0, logger: logger)
      stub_request(:get, "https://verification.didit.me/v3/session/s-1/decision/")
        .to_return(
          status: 200,
          body: "<html>#{api_key}</html>",
          headers: { "Content-Type" => "text/html; leak=#{api_key}", "X-Request-Id" => "rid-#{api_key}" }
        )

      expect { client.sessions.retrieve_decision("s-1") }.to raise_error(Didit::APIResponseValidationError) do |error|
        expect(error.message).not_to include(api_key)
        expect(error.body.to_s).not_to include(api_key)
        expect(error.headers.values.join).not_to include(api_key)
        expect(error.request_id.to_s).not_to include(api_key)
      end
      expect(lines.join("\n")).to include("rid-[redacted]")
      expect(lines.join("\n")).not_to include(api_key)
    end

    it "structurally redacts agent consent error responses regardless of JSON escaping or non-JSON truncation" do
      secret = "challenge_secret_value_0123456789"
      escaped = secret.sub("_", "\\u005f")
      cases = [
        JSON.generate({ "detail" => "echo #{secret}", secret => "val" }),
        %({"detail":"echo #{escaped}"}),
        "{\"truncated\":\"#{secret}",
        "\xFF#{secret}\xFE".b,
        ""
      ]
      cases.each do |raw|
        response = Didit::Internal::Transport::Response.new(
          status: 400,
          headers: { "x-#{secret}" => "drop", "x-request-id" => "req-#{secret}" },
          body: raw
        )
        sanitized = Didit::Internal::Errors.sanitized_response(response, [secret])
        expect(sanitized.headers.keys.join).not_to include(secret)
        expect(sanitized.headers.values.join).not_to include(secret)
        expect(sanitized.body).not_to include(secret)
      end
    end
  end
end
