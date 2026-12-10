# frozen_string_literal: true

require "uri"

module Didit
  module Internal
    # Small helpers shared by the client, webhooks and Authentication.
    # @api private
    module Util
      REQUEST_ID_HEADERS = %w[x-request-id request-id x-amzn-requestid x-correlation-id].freeze
      REDACTED = "[redacted]"
      REDACTED_BYTES = REDACTED.b.freeze
      USER_AGENT = "didit-ruby/#{Didit::VERSION} (#{RUBY_ENGINE} #{RUBY_ENGINE_VERSION}; #{RUBY_PLATFORM})".freeze
      CLIENT_HEADER = "ruby/#{Didit::VERSION}".freeze

      module_function

      # +User-Agent: didit-ruby/<version> (<engine> <version>; <platform>)+ (docs/DESIGN.md section 6).
      def user_agent
        USER_AGENT
      end

      # +X-Didit-Client: ruby/<version>+.
      def client_header
        CLIENT_HEADER
      end

      # The request id from response headers (names in lower case), if any.
      def request_id(headers)
        REQUEST_ID_HEADERS.each do |name|
          value = headers[name]
          return value unless value.nil? || value.empty?
        end
        nil
      end

      # Replaces every secret in +value+ (a String, or Hash/Array of them) with "[redacted]".
      # Matches byte-safely and merges overlapping secret spans so no prefix or suffix leaks.
      def redact(value, secrets)
        needles = secrets.compact.reject(&:empty?).map(&:b).uniq
        return value if needles.empty?

        redact_value(value, needles)
      end

      # Redacts a parsed JSON value structurally: every string (object key or value) that contains a secret
      # anywhere in it becomes "[redacted]" as a whole. Strings are compared as decoded, so the spelling
      # of the raw JSON text does not matter. A redacted key that collides with another key is numbered.
      def redact_structured(value, secrets)
        secrets = secrets.compact.reject(&:empty?)
        case value
        when String
          raw = value.encoding == Encoding::BINARY ? value : value.b
          secrets.any? { |secret| raw.include?(secret.b) } ? REDACTED : value
        when Array then value.map { |item| redact_structured(item, secrets) }
        when Hash then redact_structured_hash(value, secrets)
        else value
        end
      end

      def redact_structured_hash(value, secrets)
        # Reserve every safe key name first, so a placeholder never takes one.
        taken = value.keys.select { |key| redact_structured(key, secrets) == key }
        number = 1
        # @type var result: Hash[untyped, untyped]
        result = {}
        value.each do |key, item|
          name = key
          if redact_structured(key, secrets) != key
            loop do
              name = number == 1 ? REDACTED : "#{REDACTED}#{number}"
              number += 1
              break unless taken.include?(name)
            end
            taken << name
          end
          result[name] = redact_structured(item, secrets)
        end
        result
      end

      def redact_value(value, needles)
        case value
        when String then redact_string(value, needles)
        when Hash then value.to_h { |k, v| [redact_value(k, needles), redact_value(v, needles)] }
        when Array then value.map { |v| redact_value(v, needles) }
        else value
        end
      end

      def redact_string(value, needles)
        raw = value.encoding == Encoding::BINARY ? value : value.b
        spans = secret_spans(raw, needles)
        return value if spans.empty?

        replace_spans(raw, spans, value.encoding)
      end

      def secret_spans(raw, needles)
        # @type var spans: Array[[Integer, Integer]]
        spans = []
        needles.each do |needle|
          len = needle.bytesize
          pos = 0
          # @type var last: [Integer, Integer]?
          last = nil
          while (start = raw.index(needle, pos))
            finish = start + len
            if last && start < last[1]
              last[1] = finish if finish > last[1]
            else
              # @type var span: [Integer, Integer]
              span = [start, finish]
              last = span
              spans << span
            end
            pos = start + 1
          end
        end
        spans
      end

      def merge_spans(spans)
        return spans if spans.size <= 1

        spans.sort_by!(&:first)
        # @type var merged: Array[[Integer, Integer]]
        merged = [spans.fetch(0)]
        spans.each_with_index do |(start, finish), index|
          next if index.zero?

          last = merged.fetch(-1)
          if start < last[1]
            last[1] = finish if finish > last[1]
          else
            merged << [start, finish]
          end
        end
        merged
      end

      def replace_spans(raw, spans, encoding)
        out = String.new(encoding: Encoding::BINARY, capacity: raw.bytesize)
        cursor = 0
        merge_spans(spans).each do |start, finish|
          if start > cursor
            prefix = raw.byteslice(cursor, start - cursor)
            out << prefix if prefix
          end
          out << REDACTED_BYTES
          cursor = finish
        end
        if cursor < raw.bytesize
          tail = raw.byteslice(cursor, raw.bytesize - cursor)
          out << tail if tail
        end
        out.force_encoding(encoding)
      end

      # +scheme://host[:port]+ with the default port left out.
      def origin(uri)
        uri = URI(uri) unless uri.is_a?(URI::Generic)
        default = { "http" => 80, "https" => 443 }[uri.scheme]
        port = uri.port.nil? || uri.port == default ? "" : ":#{uri.port}"
        "#{uri.scheme}://#{uri.host&.downcase}#{port}"
      end

      # The URL without query string, fragment or credentials (for errors and logs).
      def display_url(uri)
        uri = URI(uri) unless uri.is_a?(URI::Generic)
        "#{origin(uri)}#{uri.path}"
      end

      # Sleeps between retries (a separate method, so tests can skip the wait).
      def pause(seconds)
        Kernel.sleep(seconds) if seconds.positive?
      end

      # Whether the environment variable asks for debug logging.
      def debug_from_env?
        ENV.fetch("DIDIT_LOG", "").strip.casecmp?("debug")
      end
    end
  end
end
