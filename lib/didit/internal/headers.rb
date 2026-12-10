# frozen_string_literal: true

module Didit
  module Internal
    # Builds and case-insensitively merges HTTP request headers.
    # @api private
    module Headers
      module_function

      def build(config, auth, accept:, content_type:, op_headers:, extra_headers:, http_method: :post,
                idempotency_key: nil)
        if config.default_headers.empty? && op_headers.empty? && extra_headers.empty?
          return simple(config, auth, accept: accept, content_type: content_type,
                                      http_method: http_method, idempotency_key: idempotency_key)
        end

        # @type var pairs: Array[[untyped, untyped]]
        pairs = [["Accept", accept], ["User-Agent", Util.user_agent], ["X-Didit-Client", Util.client_header]]
        # A client-wide default Idempotency-Key never counts.
        pairs.concat(config.default_headers.to_a.reject { |name, _| idempotency_name?(name) })
        credential = credential_header(config, auth)
        pairs << credential if credential
        pairs << ["Content-Type", content_type] if content_type
        pairs.concat(op_headers.reject { |_, value| value.equal?(OMIT) }.to_a)
        pairs.concat(extra_headers.to_a)
        pairs << [Request::IDEMPOTENCY_HEADER, idempotency_key] if idempotency_key
        merge(with_effective_key(pairs, http_method))
      end

      def simple(config, auth, accept:, content_type:, http_method:, idempotency_key:)
        # @type var headers: Hash[String, String]
        headers = {
          "Accept" => accept,
          "User-Agent" => Util.user_agent,
          "X-Didit-Client" => Util.client_header
        }
        credential = credential_header(config, auth)
        headers[credential[0]] = credential[1] if credential
        headers["Content-Type"] = content_type if content_type
        if idempotency_key
          Request.check_idempotency_key(idempotency_key)
          headers[Request::IDEMPOTENCY_HEADER] = snapshot(idempotency_key) if Request::KEY_METHODS.include?(http_method)
        end
        headers
      end

      def idempotency_name?(name)
        name.to_s.casecmp?(Request::IDEMPOTENCY_HEADER)
      end

      # Collapses every Idempotency-Key pair into the effective key (the last one; nil removes it),
      # validates it whatever its source, and sends it only on the allow-listed methods.
      def with_effective_key(pairs, http_method)
        keyed, others = pairs.partition { |name, _| idempotency_name?(name) }
        effective = keyed.empty? ? nil : keyed.last&.last
        return others if effective.nil?

        Request.check_idempotency_key(effective)
        return others unless Request::KEY_METHODS.include?(http_method)

        # @type var pair: [untyped, untyped]
        pair = [Request::IDEMPOTENCY_HEADER, effective]
        others + [pair]
      end

      # Header names are case-insensitive: a later value replaces an earlier one whatever its
      # case, so no header is sent twice; nil removes the header.
      def merge(pairs)
        # @type var headers: Hash[String, String]
        headers = {}
        # @type var index: Hash[String, String]
        index = {}
        pairs.each do |name, value|
          name = snapshot(name)
          lower = name.downcase
          if (existing = index[lower])
            headers.delete(existing)
          end
          if value.nil?
            index.delete(lower)
          else
            headers[name] = snapshot(value)
            index[lower] = name
          end
        end
        headers
      end

      # The credential header for +auth+, sent only to the origin the request was built for.
      def credential_header(config, auth)
        case auth
        when :api_key then ["x-api-key", config.api_key.to_s]
        when :account_token then ["Authorization", "Bearer #{config.account_token}".freeze]
        end
      end

      # Secrets to redact from errors and debug logs: client credentials plus any effective
      # credential header actually sent on the request (e.g. an extra_headers override).
      def redact_values(config, request_headers)
        base = config.redact
        # @type var extra: Array[String]?
        extra = nil
        request_headers.each do |name, value|
          next if value.empty?

          if name.casecmp?("x-api-key")
            extra = add_credential_secrets(extra, base, value)
          elsif name.casecmp?("authorization")
            extra = add_authorization_secrets(extra, base, value)
          end
        end
        extra ? (base + extra).sort_by { |secret| -secret.length }.freeze : base
      end

      def add_credential_secrets(extra, base, value)
        raw = snapshot(value)
        trimmed = strip_bytes(raw)
        return extra if trimmed.empty?

        extra = add_secret(extra, base, raw)
        trimmed == raw ? extra : add_secret(extra, base, trimmed.freeze)
      end

      def add_authorization_secrets(extra, base, value)
        raw = snapshot(value)
        trimmed = strip_bytes(raw)
        return extra if trimmed.empty?

        token = authorization_credential(trimmed)
        return extra if token && base.include?(token)

        extra = add_secret(extra, base, raw)
        extra = add_secret(extra, base, trimmed.freeze) unless trimmed == raw
        token ? add_secret(extra, base, token.freeze) : extra
      end

      def add_secret(extra, base, secret)
        secret = snapshot(secret)
        return extra if secret.empty? || base.include?(secret) || extra&.include?(secret)

        (extra || []) << secret
      end

      def authorization_credential(value)
        match = value.b.strip.match(/\A\S+\s+(\S.*)\z/mn)
        match ? match[1].to_s.force_encoding(value.encoding) : nil
      end

      def strip_bytes(value)
        value.b.strip.force_encoding(value.encoding)
      end

      def snapshot(value)
        text = value.to_s
        text.frozen? ? text : text.dup.freeze
      end
    end
  end
end
