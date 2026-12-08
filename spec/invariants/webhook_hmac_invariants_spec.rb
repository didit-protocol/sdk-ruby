# frozen_string_literal: true

require_relative "property_helper"

# Formal cryptographic & protocol invariants for Didit::Webhooks verification.
RSpec.describe "Webhook HMAC-SHA256 cryptographic invariants" do
  include InvariantHelpers

  let(:base_now) { 1_760_702_400 }
  let(:secret) { "whsec_test_invariant_0123456789abcdef" }

  def verify_reason
    yield
    :accepted
  rescue Didit::WebhookVerificationError => e
    e.reason
  end

  def build_signed_payload(rng, timestamp: base_now)
    payload = random_json_hash(rng, max_depth: 3, max_keys: 6)
    payload["timestamp"] = timestamp
    payload["webhook_type"] = "status.updated"
    payload["event_id"] = "evt_#{rng.rand(1_000_000)}"
    payload
  end

  describe "Invariant W1: constant-time signature comparison" do
    let(:w1_raw) { JSON.generate(build_signed_payload(Random.new(13_520))) }
    let(:w1_good) { sign_hmac(secret, w1_raw) }
    let(:w1_bad) { w1_good.tr("0123456789abcdef", "fedcba9876543210") }

    it "compares each attempted well-formed candidate via OpenSSL.fixed_length_secure_compare and skips malformed ones" do
      allow(OpenSSL).to receive(:fixed_length_secure_compare).and_call_original
      Didit::Webhooks.verify(w1_raw, { "X-Signature" => "#{w1_bad}, not-hex, #{w1_good}", "X-Timestamp" => base_now.to_s },
                             secret, now: base_now)
      expect(OpenSSL).to have_received(:fixed_length_secure_compare).with(w1_good, w1_bad).once
      expect(OpenSSL).to have_received(:fixed_length_secure_compare).with(w1_good, w1_good).once
      expect(OpenSSL).not_to have_received(:fixed_length_secure_compare).with(w1_good, "not-hex")
    end

    it "stops on the first valid candidate without comparing trailing candidates" do
      allow(OpenSSL).to receive(:fixed_length_secure_compare).and_call_original
      Didit::Webhooks.verify(w1_raw, { "X-Signature" => "#{w1_good}, #{w1_bad}", "X-Timestamp" => base_now.to_s },
                             secret, now: base_now)
      expect(OpenSSL).to have_received(:fixed_length_secure_compare).with(w1_good, w1_good).once
      expect(OpenSSL).not_to have_received(:fixed_length_secure_compare).with(w1_good, w1_bad)
    end

    it "relies exclusively on OpenSSL.fixed_length_secure_compare to accept a signature" do
      allow(OpenSSL).to receive(:fixed_length_secure_compare).and_return(false)
      expect(verify_reason { Didit::Webhooks.verify(w1_raw, { "X-Signature" => w1_good }, secret, now: base_now) })
        .to eq(:invalid_signature)
    end
  end

  describe "Invariant W2: exact round-trip validity for arbitrary UTF-8 and binary payloads" do
    it "verifies 150 randomized Unicode payloads via both X-Signature and X-Signature-V2" do
      rng = Random.new(13_521)
      150.times do
        key = "whsec_test_#{random_string(rng, max_len: 16)}x"
        payload = build_signed_payload(rng)
        raw = JSON.generate(payload)
        canonical = Didit::Webhooks.canonical_json(payload)
        sig_v1 = sign_hmac(key, raw)
        sig_v2 = sign_hmac(key, canonical)
        headers = { "X-Signature" => sig_v1, "X-Signature-V2" => sig_v2, "X-Timestamp" => base_now.to_s }

        # Exact raw body in UTF-8 and BINARY encodings verifies via X-Signature.
        expect(Didit::Webhooks.verify(raw, headers, key, now: base_now).verified_by).to eq("X-Signature")
        expect(Didit::Webhooks.verify(raw.b, headers, key, now: base_now).verified_by).to eq("X-Signature")

        # Key-reordered pretty JSON verifies via X-Signature-V2 and verify_parsed.
        reordered = shuffle_hash_deep(payload, rng)
        reencoded = JSON.pretty_generate(reordered)
        v2_headers = { "X-Signature-V2" => sig_v2, "X-Timestamp" => base_now.to_s }
        expect(Didit::Webhooks.verify(reencoded, v2_headers, key, now: base_now).verified_by).to eq("X-Signature-V2")
        expect(Didit::Webhooks.verify_parsed(reordered, v2_headers, key, now: base_now).verified_by)
          .to eq("X-Signature-V2")
      end
    end
  end

  describe "Invariant W3: 100% rejection of any single-bit payload, signature, or secret tamper" do
    it "rejects every single bit flip across all 64 characters of a valid X-Signature and X-Signature-V2" do
      payload = { "timestamp" => base_now, "webhook_type" => "status.updated", "status" => "Approved" }
      raw = JSON.generate(payload)
      sig_v1 = sign_hmac(secret, raw)
      sig_v2 = sign_hmac(secret, Didit::Webhooks.canonical_json(payload))

      (0...64).each do |byte_idx|
        (0...8).each do |bit_idx|
          tampered_v1 = flip_bit(sig_v1, byte_idx, bit_idx)
          tampered_v2 = flip_bit(sig_v2, byte_idx, bit_idx)
          expect(verify_reason { Didit::Webhooks.verify(raw, { "X-Signature" => tampered_v1 }, secret, now: base_now) })
            .to eq(:invalid_signature)
          v2_reason = verify_reason do
            Didit::Webhooks.verify(raw, { "X-Signature-V2" => tampered_v2 }, secret, now: base_now)
          end
          expect(v2_reason).to eq(:invalid_signature)
        end
      end
    end

    it "rejects every single-bit tamper of the raw payload across 100 randomized deliveries" do
      rng = Random.new(13_522)
      100.times do
        payload = build_signed_payload(rng)
        raw = JSON.generate(payload)
        sig_v1 = sign_hmac(secret, raw)
        headers = { "X-Signature" => sig_v1, "X-Timestamp" => base_now.to_s }

        byte_idx = rng.rand(raw.bytesize)
        bit_idx = rng.rand(8)
        tampered = flip_bit(raw, byte_idx, bit_idx)
        reason = verify_reason { Didit::Webhooks.verify(tampered, headers, secret, now: base_now) }
        expect(reason).not_to eq(:accepted)
        expect(Didit::WebhookVerificationError::REASONS).to include(reason)
      end
    end

    it "rejects every single-bit tamper, truncation, or nonzero byte extension of the secret" do
      payload = { "timestamp" => base_now, "webhook_type" => "status.updated", "status" => "Approved" }
      raw = JSON.generate(payload)
      headers = {
        "X-Signature" => sign_hmac(secret, raw),
        "X-Signature-V2" => sign_hmac(secret, Didit::Webhooks.canonical_json(payload)),
        "X-Timestamp" => base_now.to_s
      }

      (0...secret.bytesize).each do |byte_idx|
        (0...8).each do |bit_idx|
          tampered_secret = flip_bit(secret, byte_idx, bit_idx)
          expect(verify_reason { Didit::Webhooks.verify(raw, headers, tampered_secret, now: base_now) })
            .to eq(:invalid_signature)
        end
      end
      expect(verify_reason { Didit::Webhooks.verify(raw, headers, secret[0..-2], now: base_now) })
        .to eq(:invalid_signature)
      expect(verify_reason { Didit::Webhooks.verify(raw, headers, "#{secret}0", now: base_now) })
        .to eq(:invalid_signature)
    end
  end

  describe "Invariant W4: exact timestamp replay-window boundary and malformed headers" do
    it "proves |now - ts| <= tolerance accepted and |now - ts| > tolerance rejected across boundaries" do
      [0, 1, 5, 60, 300, 3600].each do |tolerance|
        [0, -tolerance, tolerance].each do |delta|
          ts = base_now + delta
          raw = JSON.generate({ "timestamp" => ts, "webhook_type" => "status.updated" })
          headers = { "X-Signature" => sign_hmac(secret, raw), "X-Timestamp" => ts.to_s }
          expect(verify_reason { Didit::Webhooks.verify(raw, headers, secret, tolerance: tolerance, now: base_now) })
            .to eq(:accepted)
        end

        [-tolerance - 1, tolerance + 1, -tolerance - 10_000, tolerance + 10_000].each do |delta|
          ts = base_now + delta
          raw = JSON.generate({ "timestamp" => ts, "webhook_type" => "status.updated" })
          headers = { "X-Signature" => sign_hmac(secret, raw), "X-Timestamp" => ts.to_s }
          expect(verify_reason { Didit::Webhooks.verify(raw, headers, secret, tolerance: tolerance, now: base_now) })
            .to eq(:timestamp_out_of_tolerance)
        end
      end
    end

    it "rejects fractional boundary exceedances, negative/overflow timestamps, and malformed X-Timestamp headers" do
      raw = JSON.generate({ "timestamp" => base_now, "webhook_type" => "status.updated" })
      hdrs = { "X-Signature" => sign_hmac(secret, raw) }

      expect(verify_reason { Didit::Webhooks.verify(raw, hdrs, secret, tolerance: 300, now: base_now + 300.0) })
        .to eq(:accepted)
      expect(verify_reason { Didit::Webhooks.verify(raw, hdrs, secret, tolerance: 300, now: base_now + 300.001) })
        .to eq(:timestamp_out_of_tolerance)
      expect(verify_reason { Didit::Webhooks.verify(raw, hdrs, secret, tolerance: 300, now: base_now - 300.001) })
        .to eq(:timestamp_out_of_tolerance)

      malformed_headers = [
        "abc", "1760702400.0", "1e9", "0x68f1e3c0", "#{base_now},#{base_now}",
        "-#{base_now}", "\x00#{base_now}".b, "#{base_now}\x00".b, ("0" * 40) + base_now.to_s
      ]
      malformed_headers.each do |bad_ts|
        reason = verify_reason do
          Didit::Webhooks.verify(raw, hdrs.merge("X-Timestamp" => bad_ts), secret, now: base_now)
        end
        expect(reason).to eq(:timestamp_mismatch)
      end

      ["\x00#{hdrs["X-Signature"]}".b, "#{hdrs["X-Signature"]}\x00".b].each do |nul_sig|
        expect(verify_reason { Didit::Webhooks.verify(raw, { "X-Signature" => nul_sig }, secret, now: base_now) })
          .to eq(:invalid_signature)
      end
    end
  end

  describe "Invariant W5: canonical JSON permutation invariance and idempotence" do
    it "is invariant under arbitrary key permutations and idempotent under re-parsing" do
      rng = Random.new(13_523)
      150.times do
        payload = random_json_hash(rng, max_depth: 3, max_keys: 6)
        first = Didit::Webhooks.canonical_json(payload)
        shuffled = Didit::Webhooks.canonical_json(shuffle_hash_deep(payload, rng))
        reparsed = Didit::Webhooks.canonical_json(JSON.parse(first))

        expect(shuffled).to eq(first)
        expect(reparsed).to eq(first)
      end
    end
  end
end
