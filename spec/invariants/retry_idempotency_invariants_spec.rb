# frozen_string_literal: true

require_relative "property_helper"

# Formal protocol invariants for retries, exponential backoff, Retry-After and idempotency keys.
RSpec.describe "Retry and idempotency protocol invariants" do
  include InvariantHelpers

  let(:req) { Didit::Internal::Request }
  let(:config) { Didit::Internal::Config.new(api_key: "sk_test_invariants") }

  def prepared_for(http_method, idempotency_key: nil, max_retries: 2)
    raw = { max_retries: max_retries }
    raw[:idempotency_key] = idempotency_key if idempotency_key
    req.prepare(config, http_method, "/v3/session/", req.options(config, raw))
  end

  describe "Invariant R1: exponential backoff ceiling monotonicity and max-cap bounds" do
    it "proves ceiling is monotonically non-decreasing and every jittered delay stays in [0, min(8, 0.5*2^n)]" do
      prev_ceiling = 0.0
      samples = [0.0, 0.0001, 0.25, 0.5, 0.75, 0.999999]
      (0..60).each do |n|
        ceiling = [req::MAX_RETRY_DELAY, req::INITIAL_RETRY_DELAY * (2**n)].min
        expect(ceiling).to be >= prev_ceiling
        expect(ceiling).to be <= req::MAX_RETRY_DELAY
        prev_ceiling = ceiling

        samples.each do |sample|
          allow(Kernel).to receive(:rand).and_return(sample)
          delay = req.backoff(n)
          expect(delay).to be_finite
          expect(delay).to be >= 0.0
          expect(delay).to be <= ceiling
          expect(delay).to be <= req::MAX_RETRY_DELAY
        end
      end
    end

    it "bounds Retry-After strictly within [0.0, 60.0] or nil across randomized inputs" do
      rng = Random.new(13_530)
      now = Time.utc(2026, 6, 1, 12, 0, 0)
      100.times do
        sec = rng.rand(0.0..500.0).round(3)
        expect(req.retry_after(sec.to_s, now: now)).to be_between(0.0, req::MAX_RETRY_AFTER)

        delta = rng.rand(-3600..3600)
        date_delay = req.retry_after((now + delta).httpdate, now: now)
        expect(date_delay).to be_between(0.0, req::MAX_RETRY_AFTER)
      end

      ["-1", "-0.1", "NaN", "Infinity", "-Infinity", "1e2", "", "garbage", nil].each do |bad|
        expect(req.retry_after(bad, now: now)).to be_nil
      end
    end
  end

  describe "Invariant R2: exhaustive HTTP method x status x idempotency-key retry matrix" do
    it "proves exact retryability across all 4xx and 5xx statuses for every HTTP method" do
      all_methods = %i[get head put delete options post patch]
      key_in_progress = '{"code":"idempotency_key_in_progress"}'
      other_conflict = '{"code":"idempotency_key_reused"}'

      all_methods.each do |method|
        [nil, "idem-key-123"].each do |key|
          prepared = prepared_for(method, idempotency_key: key)
          idempotent = req::IDEMPOTENT.include?(method)
          keyed_post_patch = key && req::RETRYABLE_WITH_KEY.include?(method)
          safe = idempotent || keyed_post_patch
          carries_key = key && req::KEY_METHODS.include?(method)

          (400..599).each do |status|
            response = Didit::Internal::Transport::Response.new(status: status, headers: {}, body: "{}")
            expected = if status == 429
                         true
                       elsif safe && (status == 408 || status >= 500)
                         true
                       else
                         false
                       end
            expect(req.retry_status?(prepared, response)).to eq(expected),
                                                             "method=#{method} key=#{key.inspect} status=#{status}"
          end

          # Explicit 409 idempotency_key_in_progress vs other 409 conflict bodies
          in_progress_res = Didit::Internal::Transport::Response.new(status: 409, headers: {}, body: key_in_progress)
          reused_res = Didit::Internal::Transport::Response.new(status: 409, headers: {}, body: other_conflict)
          expect(req.retry_status?(prepared, in_progress_res)).to eq(Boolean(carries_key))
          expect(req.retry_status?(prepared, reused_res)).to be(false)
        end
      end
    end

    def Boolean(value) # rubocop:disable Naming/MethodName
      !value.nil? && value != false
    end

    it "never retries non-idempotent POST/PATCH after sent failures, and always retries not-sent failures" do
      sent_fail = Didit::Internal::Transport::Failure.new(Net::ReadTimeout.new("read"), sent: true)
      not_sent_fail = Didit::Internal::Transport::Failure.new(Errno::ECONNREFUSED.new, sent: false)

      %i[post patch].each do |method|
        unkeyed = prepared_for(method)
        keyed = prepared_for(method, idempotency_key: "key-1")
        expect(req.retry_failure?(unkeyed, sent_fail)).to be(false)
        expect(req.retry_failure?(unkeyed, not_sent_fail)).to be(true)
        expect(req.retry_failure?(keyed, sent_fail)).to be(true)
        expect(req.retry_failure?(keyed, not_sent_fail)).to be(true)
      end
    end
  end

  describe "Invariant R3: bounded attempt count and stream-abort safety" do
    it "never exceeds max_retries + 1 attempts and never retries after a chunk has streamed" do
      allow(Didit::Internal::Util).to receive(:pause)
      fake_transport = instance_double(Didit::Internal::Transport)

      (0..4).each do |max_retries|
        attempts = 0
        allow(fake_transport).to receive(:execute) do
          attempts += 1
          Didit::Internal::Transport::Response.new(status: 503, headers: {}, body: "{}")
        end
        prepared = prepared_for(:get, max_retries: max_retries)
        result = req.perform(config, fake_transport, prepared)
        expect(attempts).to eq(max_retries + 1)
        expect(result.retries_taken).to eq(max_retries)
      end

      # Streaming abort: once any byte is yielded, retry MUST NOT occur.
      stream_attempts = 0
      allow(fake_transport).to receive(:execute) do |*_args, &block|
        stream_attempts += 1
        block&.call("partial")
        raise Didit::Internal::Transport::Failure.new(EOFError.new("mid-stream"), sent: true)
      end
      prepared = prepared_for(:get, max_retries: 3)
      expect { req.perform(config, fake_transport, prepared) { |_chunk| nil } }
        .to raise_error(Didit::APIConnectionError)
      expect(stream_attempts).to eq(1)
    end
  end

  describe "Invariant R4: Idempotency-Key ASCII boundary and scope isolation" do
    it "accepts exact printable ASCII boundaries (length 1..255, no edge spaces) and rejects all invalid keys" do
      expect(req.check_idempotency_key("!")).to eq("!")
      expect(req.check_idempotency_key("~")).to eq("~")
      expect(req.check_idempotency_key("a b")).to eq("a b")
      expect(req.check_idempotency_key("a" * 255)).to eq("a" * 255)

      ["", "a" * 256, " abc", "abc ", " ", "a\tb", "a\nb", "a\rb", "a\x7fb", "a\x00b", "café", nil, 123].each do |bad|
        expect { req.check_idempotency_key(bad) }.to raise_error(Didit::ConfigurationError)
      end

      # Client-wide default Idempotency-Key must never be transmitted.
      cfg_with_default = Didit::Internal::Config.new(api_key: "sk_test",
                                                     default_headers: { "Idempotency-Key" => "client-wide" })
      prepared = req.prepare(cfg_with_default, :post, "/v3/session/", req.options(cfg_with_default, nil))
      expect(prepared.headers.keys.map(&:downcase)).not_to include("idempotency-key")
    end
  end
end
