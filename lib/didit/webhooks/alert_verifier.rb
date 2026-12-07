# frozen_string_literal: true

require "openssl"

module Didit
  module Webhooks
    # One Alert webhook verification. {Didit::Webhooks.verify_alert} is the public entry point.
    #
    # Alert webhooks sign +"<X-Timestamp>.<raw body>"+ with +X-Signature-V2+, unlike verification
    # webhooks, so this shares only the input checks with {Verifier}.
    #
    # @api private
    class AlertVerifier < Verifier
      # X-Timestamp of an alert: unix seconds, digits only.
      ALERT_TIMESTAMP_HEADER = /\A[0-9]{1,31}\z/

      # @return [Alert]
      def verify_alert(raw_body)
        raw = body_bytes(raw_body)
        timestamp = alert_timestamp
        unless @headers.present?(HEADER_SIGNATURE_V2)
          raise failure(:missing_signature, "The request has no X-Signature-V2 header.")
        end

        message = "#{timestamp}.".b + raw
        unless @keys.any? { |key| alert_signed?(key, message) }
          raise failure(:invalid_signature,
                        "X-Signature-V2 does not match: check that the secret is the full Alert webhook " \
                        "secret (with whsec_) and that the raw body reaches verify_alert unchanged.")
        end

        Alert.build(parse_json(raw))
      end

      private

      # The X-Timestamp header exactly as signed, once it is well formed and within tolerance.
      def alert_timestamp
        header = @headers.timestamp
        unless header&.match?(ALERT_TIMESTAMP_HEADER)
          raise failure(:missing_timestamp, "The request has no valid X-Timestamp header (unix seconds).")
        end

        seconds = Integer(header, 10)
        return header if seconds < MAX_TIMESTAMP && (@now - seconds).abs <= @tolerance

        raise failure(:timestamp_out_of_tolerance,
                      "X-Timestamp is more than #{@tolerance} seconds away from now: a delayed or replayed " \
                      "delivery, or a clock that is off.")
      end

      def alert_signed?(key, message)
        expected = OpenSSL::HMAC.hexdigest("SHA256", key, message)
        @headers.signatures(HEADER_SIGNATURE_V2).any? do |candidate|
          OpenSSL.fixed_length_secure_compare(expected, candidate)
        end
      end
    end
  end
end
