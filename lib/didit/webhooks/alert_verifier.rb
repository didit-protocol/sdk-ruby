# frozen_string_literal: true

require "openssl"

module Didit
  module Webhooks
    # One Alert webhook verification (docs/DESIGN.md section 9.5). {Didit::Webhooks.verify_alert}
    # is the public entry point.
    #
    # Alert webhooks sign +"<X-Timestamp>.<raw body>"+ with +X-Signature-V2+, unlike verification
    # webhooks, so this shares only the input checks with {Verifier}. Both headers are checked
    # exactly as received, before the body is touched: never trimmed, never split on commas, and
    # a repeated header is malformed.
    #
    # @api private
    class AlertVerifier < Verifier
      # X-Timestamp of an alert: unix seconds, 1 to 20 ASCII digits, nothing else.
      ALERT_TIMESTAMP_HEADER = /\A[0-9]{1,20}\z/
      # X-Signature-V2 of an alert: one lowercase hex HMAC-SHA256, nothing else.
      ALERT_SIGNATURE_HEADER = /\A[0-9a-f]{64}\z/

      # Earlier json parsers accept comments and non-JSON escapes. Check the tokens
      # before JSON.parse enforces the object/array grammar and nesting limit.
      JSON_ESCAPE = %r{\\(?:["\\/bfnrt]|u(?:[dD][89aAbB]\h{2}\\u[dD][c-fC-F]\h{2}|(?![dD][89a-fA-F])\h{4}))}
      JSON_STRING = /"(?:[^"\\\x00-\x1f]++|#{JSON_ESCAPE})*+"/
      JSON_NUMBER = /-?(?:0|[1-9]\d*)(?:\.\d+)?(?:[eE][+-]?\d+)?/
      JSON_TOKENS = /\A(?:#{JSON_STRING}|#{JSON_NUMBER}|true|false|null|[{}\[\],: \r\n\t]++)*+\z/

      # @return [Alert]
      def verify_alert(raw_body)
        timestamp = alert_timestamp
        signature = alert_signature
        unless raw_body.is_a?(String)
          raise failure(:invalid_payload, "The webhook body must be the raw request body as a String, " \
                                          "not a #{raw_body.class}.")
        end

        # One private copy, taken after the header checks: what is verified is what gets parsed,
        # even when the caller reuses its request buffer meanwhile.
        bytes = raw_body.b
        unless @keys.any? { |key| alert_signed?(key, timestamp, bytes, signature) }
          raise failure(:invalid_signature,
                        "X-Signature-V2 does not match: check that the secret is the full Alert webhook " \
                        "secret (with whsec_) and that the raw body reaches verify_alert unchanged.")
        end

        payload = parse_alert(body_utf8(bytes))
        unless payload["webhook_type"].is_a?(String)
          raise failure(:invalid_payload, "The alert has no string \"webhook_type\".")
        end

        Alert.build(payload)
      end

      private

      def parse_alert(text)
        raise failure(:invalid_payload, "The alert body is not valid JSON.") unless JSON_TOKENS.match?(text)

        validate_parsed(parse_json(text))
      end

      # The one value of a header as received; nil when absent, :malformed when repeated or not a String.
      def single(name)
        values = @headers.received(name)
        return if values.empty?
        return :malformed unless values.size == 1 && values.first.is_a?(String)

        values.first
      end

      # The X-Timestamp header exactly as signed, once it is well formed and within tolerance.
      def alert_timestamp
        header = single(HEADER_TIMESTAMP)
        unless header.is_a?(String) && header.ascii_only? && header.match?(ALERT_TIMESTAMP_HEADER)
          raise failure(:missing_timestamp, "The request has no valid X-Timestamp header (unix seconds).")
        end

        seconds = Integer(header, 10)
        return header if seconds < MAX_TIMESTAMP && (@now - seconds).abs <= @tolerance

        raise failure(:timestamp_out_of_tolerance,
                      "X-Timestamp is more than #{@tolerance} seconds away from now: a delayed or replayed " \
                      "delivery, or a clock that is off.")
      end

      # The X-Signature-V2 header, once it is one well-formed lowercase hex value.
      def alert_signature
        header = single(HEADER_SIGNATURE_V2)
        raise failure(:missing_signature, "The request has no X-Signature-V2 header.") if header.nil? || header == ""
        return header if header.is_a?(String) && header.ascii_only? && header.match?(ALERT_SIGNATURE_HEADER)

        raise failure(:invalid_signature,
                      "X-Signature-V2 is not one lowercase hex HMAC-SHA256 (64 characters, no spaces or commas).")
      end

      # HMAC over the timestamp, a period and the body bytes.
      def alert_signed?(key, timestamp, bytes, signature)
        hmac = OpenSSL::HMAC.new(key, "SHA256")
        hmac.update("#{timestamp}.")
        hmac.update(bytes)
        OpenSSL.fixed_length_secure_compare(hmac.hexdigest, signature)
      end
    end
  end
end
