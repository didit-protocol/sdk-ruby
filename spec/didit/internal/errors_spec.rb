# frozen_string_literal: true

RSpec.describe Didit::Internal::Errors do
  include ApiHelpers

  def call_with(status:, body:, content_type: "application/json", headers: {})
    stub_api(status: status, body: body, content_type: content_type, headers: headers)
    generated_test_client.sessions.retrieve_decision("s-1")
  end

  {
    400 => Didit::BadRequestError, 401 => Didit::AuthenticationError, 403 => Didit::PermissionDeniedError,
    404 => Didit::NotFoundError, 409 => Didit::ConflictError, 422 => Didit::UnprocessableEntityError,
    429 => Didit::RateLimitError, 500 => Didit::InternalServerError, 502 => Didit::InternalServerError,
    503 => Didit::InternalServerError, 418 => Didit::APIStatusError, 302 => Didit::APIStatusError
  }.each do |status, klass|
    it "maps HTTP #{status} to #{klass}" do
      expect { call_with(status: status, body: '{"detail":"nope"}') }.to raise_error(klass) do |error|
        expect(error).to be_a(Didit::APIStatusError)
        expect(error).to be_a(Didit::DiditError)
        expect(error.status).to eq(status)
        expect(error.status_code).to eq(status)
        expect(error.body).to eq({ "detail" => "nope" })
        expect(error.message).to eq("HTTP #{status}: nope")
      end
    end
  end

  it "takes the detail from the usual keys" do
    {
      '{"message":"m"}' => "HTTP 400: m",
      '{"error":"e"}' => "HTTP 400: e",
      '{"error":"invalid_grant","error_description":"expired"}' => "HTTP 400: invalid_grant: expired",
      '{"email":["Enter a valid email."],"name":"too long"}' => "HTTP 400: email: Enter a valid email.; name: too long",
      '["first","second"]' => "HTTP 400: first; second",
      "{}" => "HTTP 400"
    }.each do |body, message|
      expect { call_with(status: 400, body: body) }.to raise_error(Didit::BadRequestError, message)
    end
  end

  it "keeps a text body and leaves long ones out of the message" do
    expect { call_with(status: 502, body: "Bad gateway", content_type: "text/plain") }
      .to raise_error(Didit::InternalServerError, "HTTP 502: Bad gateway") { |e| expect(e.body).to eq("Bad gateway") }
    expect { call_with(status: 502, body: "x" * 600, content_type: "text/html") }
      .to raise_error(Didit::InternalServerError, "HTTP 502")
    expect { call_with(status: 500, body: "", content_type: nil) }
      .to raise_error(Didit::InternalServerError, "HTTP 500") { |e| expect(e.body).to be_nil }
  end

  it "reads the request id from the usual headers and adds it to the message" do
    %w[X-Request-Id Request-Id X-Amzn-Requestid X-Correlation-Id].each do |name|
      expect { call_with(status: 404, body: '{"detail":"gone"}', headers: { name => "req-42" }) }
        .to raise_error(Didit::NotFoundError, "HTTP 404: gone (request id req-42)") do |error|
          expect(error.request_id).to eq("req-42")
          expect(error.headers[name.downcase]).to eq("req-42")
        end
    end
  end

  it "never includes the API key or the account token in the message or body" do
    echoed = %({"detail":"bad key #{ApiHelpers::TEST_API_KEY}","token":"#{ApiHelpers::TEST_ACCOUNT_TOKEN}"})
    expect { call_with(status: 403, body: echoed) }.to raise_error(Didit::PermissionDeniedError) do |error|
      expect(error.message).to eq("HTTP 403: bad key [redacted]")
      expect(error.body).to eq({ "detail" => "bad key [redacted]", "token" => "[redacted]" })
      expect(error.inspect).not_to include(ApiHelpers::TEST_API_KEY)
    end
  end

  it "redacts per-request overridden x-api-key and Authorization credentials from errors" do
    override_key = "sk_per_request_override_123"
    override_token = "tok_per_request_override_456"
    stub_api(
      status: 401,
      body: %({"detail":"bad #{override_key} #{override_token}"}),
      headers: { "X-Request-Id" => "rid-#{override_key}-#{override_token}" }
    )
    extra = { "X-API-Key" => override_key, "authorization" => "Bearer #{override_token}" }
    call = -> { generated_test_client.sessions.retrieve_decision("s-1", request_options: { extra_headers: extra }) }
    expect(&call).to raise_error(Didit::AuthenticationError) do |error|
      expect(error.message).not_to include(override_key, override_token)
      expect(error.request_id).to eq("rid-[redacted]-[redacted]")
      expect(error.headers["x-request-id"]).to eq("rid-[redacted]-[redacted]")
      expect(error.body).to eq({ "detail" => "bad [redacted] [redacted]" })
    end
  end

  it "redacts both the token and normalized header for Authorization overrides with leading whitespace" do
    override_token = "tok_padded_override_789"
    normalized = "Bearer #{override_token}"
    padded = "  \t #{normalized}  "
    expect(Didit::Internal::Headers.authorization_credential(padded)).to eq(override_token)

    [
      [normalized, override_token],
      [override_token, normalized]
    ].each do |body_echo, request_id_echo|
      stub_api(
        status: 401,
        body: %({"detail":"rejected #{body_echo}"}),
        headers: { "X-Request-Id" => "rid-#{request_id_echo}" }
      )
      call = lambda do
        generated_test_client.sessions.retrieve_decision(
          "s-1", request_options: { extra_headers: { "Authorization" => padded } }
        )
      end
      expect(&call).to raise_error(Didit::AuthenticationError) do |error|
        expect(error.message).not_to include(override_token, normalized)
        expect(error.body).to eq({ "detail" => "rejected [redacted]" })
        expect(error.request_id).to eq("rid-[redacted]")
        expect(error.headers["x-request-id"]).to eq("rid-[redacted]")
      end
    end
  end

  it "preserves and redacts mutable credential overrides mutated before with_raw_response#parse" do
    override_key = +"sk_mutable_override_123"
    override_auth = +"  Bearer tok_mutable_override_456  "
    calls = stub_api(
      status: 200,
      content_type: "text/html; leak=sk_mutable_override_123",
      body: "<html>sk_mutable_override_123 Bearer tok_mutable_override_456 tok_mutable_override_456</html>",
      headers: { "X-Request-Id" => "rid-sk_mutable_override_123-tok_mutable_override_456" }
    )
    raw = generated_test_client.with_raw_response.sessions.retrieve_decision(
      "s-1", request_options: { extra_headers: { "x-api-key" => override_key, "Authorization" => override_auth } }
    )
    expect(header(calls.requests.first, "x-api-key")).to eq("sk_mutable_override_123")
    expect(header(calls.requests.first, "Authorization")).to eq("Bearer tok_mutable_override_456")

    override_key.replace("decoy-key")
    override_auth.replace("Bearer decoy-token")

    expect { raw.parse }.to raise_error(Didit::APIResponseValidationError) do |error|
      expect(error.body).to eq("<html>[redacted] [redacted] [redacted]</html>")
      expect(error.request_id).to eq("rid-[redacted]-[redacted]")
      expect(error.headers["content-type"]).to eq("text/html; leak=[redacted]")
      expect(error.message).not_to include("sk_mutable_override_123", "tok_mutable_override_456")
    end
  end

  it "preserves and redacts mutable default_headers credentials mutated after client construction" do
    default_auth = +"  Bearer tok_default_mutable_789  "
    client = generated_test_client(default_headers: { "Authorization" => default_auth })
    default_auth.replace("Bearer decoy-default")

    calls = stub_api(
      status: 401,
      body: '{"detail":"bad Bearer tok_default_mutable_789 tok_default_mutable_789"}',
      headers: { "X-Request-Id" => "rid-tok_default_mutable_789" }
    )
    expect { client.sessions.retrieve_decision("s-1") }.to raise_error(Didit::AuthenticationError) do |error|
      expect(header(calls.requests.first, "Authorization")).to eq("Bearer tok_default_mutable_789")
      expect(error.body).to eq({ "detail" => "bad [redacted] [redacted]" })
      expect(error.request_id).to eq("rid-[redacted]")
    end
  end

  it "redacts longer credentials before shorter configured prefixes without leaking suffixes" do
    client = Didit::Client.new(api_key: "sk_prefix", account_token: "tok_prefix", max_retries: 0)
    stub_api(
      status: 401,
      body: '{"detail":"bad sk_prefix_override_suffix Bearer tok_prefix_override_suffix tok_prefix_override_suffix"}',
      headers: { "X-Request-Id" => "rid-sk_prefix_override_suffix-tok_prefix_override_suffix" }
    )
    extra = {
      "x-api-key" => "sk_prefix_override_suffix",
      "Authorization" => "  Bearer tok_prefix_override_suffix  "
    }
    call = -> { client.sessions.retrieve_decision("s-1", request_options: { extra_headers: extra }) }
    expect(&call).to raise_error(Didit::AuthenticationError) do |error|
      expect(error.body).to eq({ "detail" => "bad [redacted] [redacted] [redacted]" })
      expect(error.request_id).to eq("rid-[redacted]-[redacted]")
      expect(error.message).not_to include("override_suffix", "sk_prefix", "tok_prefix")
    end
    expect(Didit::Internal::Util.redact("bad act_secret_tail", %w[act act_secret_tail])).to eq("bad [redacted]")
  end

  it "redacts the union of overlapping secret spans without leaking suffixes" do
    client = Didit::Client.new(api_key: "key_overlap_private", max_retries: 0)
    stub_api(
      status: 401,
      body: '{"detail":"bad Bearer key_overlap_private"}',
      headers: { "X-Request-Id" => "rid-Bearer key_overlap_private" }
    )
    extra = { "x-api-key" => "key_overlap_private", "Authorization" => "Bearer key_overlap" }
    call = -> { client.sessions.retrieve_decision("s-1", request_options: { extra_headers: extra }) }
    expect(&call).to raise_error(Didit::AuthenticationError) do |error|
      expect(error.body).to eq({ "detail" => "bad [redacted]" })
      expect(error.request_id).to eq("rid-[redacted]")
      expect(error.headers["x-request-id"]).to eq("rid-[redacted]")
      expect(error.message).not_to include("key_overlap_private", "_private", "key_overlap")
    end

    expect(Didit::Internal::Util.redact("xabcdey", %w[abc bcd cde])).to eq("x[redacted]y")
    expect(Didit::Internal::Util.redact("ababa", ["aba"])).to eq("[redacted]")
    expect(Didit::Internal::Util.redact("foobar", %w[foo bar])).to eq("[redacted][redacted]")
  end

  it "redacts overlapping spans on non-JSON validation errors too" do
    client = Didit::Client.new(api_key: "key_overlap_private", max_retries: 0)
    stub_api(
      status: 200,
      content_type: "text/html; leak=Bearer key_overlap_private",
      body: "<html>Bearer key_overlap_private</html>",
      headers: { "X-Request-Id" => "rid-Bearer key_overlap_private" }
    )
    extra = { "x-api-key" => "key_overlap_private", "Authorization" => "Bearer key_overlap" }
    call = -> { client.sessions.retrieve_decision("s-1", request_options: { extra_headers: extra }) }
    expect(&call).to raise_error(Didit::APIResponseValidationError) do |error|
      expect(error.body).to eq("<html>[redacted]</html>")
      expect(error.request_id).to eq("rid-[redacted]")
      expect(error.headers["content-type"]).to eq("text/html; leak=[redacted]")
      expect(error.message).not_to include("key_overlap_private", "_private", "key_overlap")
    end
  end

  it "raises APIResponseValidationError for a 2xx that is not JSON" do
    expect { call_with(status: 200, body: "<html>#{ApiHelpers::TEST_API_KEY}</html>", content_type: "text/html") }
      .to raise_error(Didit::APIResponseValidationError,
                      %r{Expected a JSON response from GET /v3/session/s-1/decision/}) do |e|
        expect(e.status).to eq(200)
        expect(e.body).to eq("<html>[redacted]</html>")
      end
  end

  it "raises APIResponseValidationError for invalid UTF-8" do
    expect { call_with(status: 200, body: "\xff\xfe".b) }.to raise_error(Didit::APIResponseValidationError)
  end

  it "builds status errors for invalid UTF-8 bodies without raising" do
    error = described_class.status_error(status: 500, headers: {}, raw_body: "\xffbad".b)
    expect(error.body).to eq("�bad")
  end

  it "keeps machine-readable reasons on the verification errors" do
    expect(Didit::WebhookVerificationError.new(:invalid_signature, "x").reason).to eq(:invalid_signature)
    expect(Didit::TokenVerificationError.new(:expired, "x").reason).to eq(:expired)
    expect(Didit::WebhookVerificationError::REASONS).to include(:missing_timestamp, :invalid_payload)
    expect(Didit::TokenVerificationError::REASONS).to include(:unknown_key, :invalid_audience)
  end

  it "redacts invalid UTF-8 headers in status errors and sanitized responses without raising" do
    bad_header = "rid-\xff-key_one-tok_two".b.force_encoding(Encoding::UTF_8)
    redacted = described_class.status_error(
      status: 502,
      headers: { "x-request-id" => bad_header },
      raw_body: '{"detail":"bad"}',
      redact: %w[key_one tok_two]
    )
    expect(redacted).to be_a(Didit::InternalServerError)
    expect(redacted.request_id).to eq("rid-\xff-[redacted]-[redacted]".b.force_encoding(Encoding::UTF_8))

    bad_name = "x-\xff-secret_one".b.force_encoding(Encoding::UTF_8)
    raw_response = Didit::Internal::Transport::Response.new(
      status: 400, headers: { bad_name => "drop", "x-note" => "ok \xff".b }, body: '{"detail":"ok"}'
    )
    sanitized = described_class.sanitized_response(raw_response, %w[secret_one clé_secrète])
    expect(sanitized.headers).to eq({ "x-note" => "ok \xff".b })
  end

  it "drops malformed header names before comparing consent secrets, including non-ASCII uppercase secrets" do
    secret = "SECRET-\u00C9-0123456789"
    malformed_utf8 = "x-\xff-#{secret}".b.force_encoding(Encoding::UTF_8)
    malformed_binary = "x-\xff-#{secret}".b
    raw_response = Didit::Internal::Transport::Response.new(
      status: 400,
      headers: {
        malformed_utf8 => "drop1",
        malformed_binary => "drop2",
        "x-#{secret}" => "drop3",
        "bad name" => "drop4",
        "" => "drop5",
        "x-keep" => "ok"
      },
      body: '{"error":"invalid_grant"}'
    )

    sanitized = described_class.sanitized_response(raw_response, [secret])
    expect(sanitized.headers).to eq({ "x-keep" => "ok" })
  end

  it "has connection errors that carry the method and URL without the query" do
    error = Didit::APIConnectionError.new(http_method: "GET", url: "https://x/y")
    expect(error.message).to eq("Connection error.")
    expect(error.http_method).to eq("GET")
    expect(Didit::APITimeoutError.new.message).to eq("Request timed out.")
    expect(Didit::APITimeoutError.new).to be_a(Didit::APIConnectionError)
  end
end
