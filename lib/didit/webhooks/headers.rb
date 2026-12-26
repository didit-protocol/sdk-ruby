# frozen_string_literal: true

module Didit
  module Webhooks
    # The webhook headers of a request, read from whatever the framework has.
    #
    # Accepts a Hash with header names in any case, a Rack env (+HTTP_X_SIGNATURE_V2+, which is
    # also what Rails +request.headers+ and Sinatra +request.env+ yield), or any object whose
    # +each+ yields +[name, value]+ pairs (Net::HTTPHeader, an Array of pairs). Values may be
    # Strings or Arrays of Strings. Empty values count as absent.
    #
    # @api private
    class Headers
      # Header names (lower case) the verifier reads.
      WANTED = [
        HEADER_SIGNATURE, HEADER_SIGNATURE_V2, HEADER_SIGNATURE_SIMPLE,
        HEADER_SIGNATURE_PREVIOUS, HEADER_SIGNATURE_V2_PREVIOUS, HEADER_SIGNATURE_SIMPLE_PREVIOUS,
        HEADER_TIMESTAMP
      ].map(&:downcase).freeze

      # Exact lookup for common header casings and Rack HTTP_* keys (zero allocations on hit).
      FAST_KEYS = begin
        # @type var map: Hash[String, String]
        map = {}
        [
          HEADER_SIGNATURE, HEADER_SIGNATURE_V2, HEADER_SIGNATURE_SIMPLE,
          HEADER_SIGNATURE_PREVIOUS, HEADER_SIGNATURE_V2_PREVIOUS, HEADER_SIGNATURE_SIMPLE_PREVIOUS,
          HEADER_TIMESTAMP
        ].each do |name|
          lower = name.downcase.freeze
          rack = "HTTP_#{name.upcase.tr("-", "_")}".freeze
          map[name] = lower
          map[lower] = lower
          map[name.upcase.freeze] = lower
          map[rack] = lower
          map[rack.downcase.freeze] = lower
        end
        map.freeze
      end

      WANTED_SET = WANTED.to_h { |k| [k, true] }.freeze
      EMPTY_ARRAY = begin
        # @type var empty: Array[String]
        empty = []
        empty.freeze
      end
      SIGNATURE_V2_KEY = HEADER_SIGNATURE_V2.downcase.freeze
      TIMESTAMP_KEY = HEADER_TIMESTAMP.downcase.freeze
      RAW_KEYS = [TIMESTAMP_KEY, SIGNATURE_V2_KEY].freeze

      # A well-formed signature: 64 lowercase hex characters.
      HEX = /\A[0-9a-f]{64}\z/

      # The first non-empty value of +X-Timestamp+, stripped.
      attr_reader :timestamp

      # @raise [Didit::ConfigurationError] when +source+ cannot be enumerated
      def initialize(source, raw: false)
        unless source.respond_to?(:each)
          raise ConfigurationError,
                "headers must be a Hash, a Rack env or [name, value] pairs, not #{source.class}."
        end

        @timestamp = nil
        @parts = {}
        @signatures = {}
        @received = {}
        if raw
          source.each { |name, value| add_received(name, value) }
        else
          source.each { |name, value| add(name, value) }
        end
      end

      # Whether the header has a non-empty value.
      def present?(name)
        key = FAST_KEYS[name] || name.downcase
        key == TIMESTAMP_KEY ? !@timestamp.nil? : @parts.key?(key)
      end

      # The well-formed signatures a header carries. A proxy may have joined repeated
      # headers with commas, so every comma-separated part counts.
      def signatures(name)
        @signatures[FAST_KEYS[name] || name.downcase] || EMPTY_ARRAY
      end

      # Every value of a header exactly as received: not stripped, not split, empty ones kept.
      # A non-String value keeps its type (the readers above take an Integer as its decimal text).
      def received(name)
        @received.fetch(name.downcase, [])
      end

      private

      def add_received(name, value)
        key = header_key(name)
        return unless key && RAW_KEYS.include?(key)

        received = (@received[key] ||= [])
        values = value.is_a?(Array) ? value : [value]
        values.each { |item| received << (item.is_a?(String) ? item.dup : item) }
      end

      def add(name, value)
        key = header_key(name)
        return unless key

        if value.is_a?(Array)
          value.each { |item| add_item(key, item) }
        else
          add_item(key, value)
        end
      end

      def add_item(key, item)
        item = item.to_s if item.is_a?(Integer)
        return unless item.is_a?(String)

        text = clean_value(item)
        return if text.empty?

        if key == TIMESTAMP_KEY
          @timestamp ||= text
        else
          add_signature_parts(key, text)
        end
      end

      def clean_value(item)
        return "" if item.empty?

        if item.ascii_only?
          return item if item.frozen? && !ascii_whitespace?(item.getbyte(0)) && !ascii_whitespace?(item.getbyte(-1))

          trimmed = trim_ascii_whitespace(item)
          return trimmed.equal?(item) ? item.dup : trimmed
        end

        trim_ascii_whitespace(item.b)
      end

      # Strips ASCII whitespace only (never NUL bytes, which Ruby's String#strip removes) in linear time.
      def trim_ascii_whitespace(str)
        len = str.bytesize
        start = 0
        start += 1 while start < len && ascii_whitespace?(str.getbyte(start))
        return "" if start == len

        finish = len - 1
        finish -= 1 while finish > start && ascii_whitespace?(str.getbyte(finish))
        return str if start.zero? && finish == len - 1

        str.byteslice(start, finish - start + 1) || ""
      end

      def ascii_whitespace?(byte)
        case byte
        when 9..13, 32 then true
        else false
        end
      end

      def add_signature_parts(key, text)
        if text.include?(",")
          text.split(",").each do |raw_part|
            part = trim_ascii_whitespace(raw_part)
            record_part(key, part) unless part.empty?
          end
        else
          record_part(key, text)
        end
      end

      def record_part(key, part)
        @parts[key] = true
        (@signatures[key] ||= []) << part if HEX.match?(part)
      end

      def header_key(name)
        name = name.name if name.is_a?(Symbol)
        return unless name.is_a?(String)

        fast = FAST_KEYS[name]
        return fast if fast
        return unless candidate_name?(name)

        key = name.b.strip.downcase
        key = key.delete_prefix("http_").tr("_", "-") if key.start_with?("http_")
        key if WANTED_SET.key?(key)
      end

      # Fast zero-allocation prefilter for Rack env and non-Didit headers.
      def candidate_name?(name)
        len = name.bytesize
        return false if len < 11

        case name.getbyte(0)
        when 0..32 then true # leading whitespace: fall back to full normalization
        when 88, 120 then name.getbyte(1) == 45 && start_sig_or_ts?(name.getbyte(2))
        when 72, 104
          len >= 16 && x_byte?(name.getbyte(5)) && start_sig_or_ts?(name.getbyte(7))
        else false
        end
      end

      def x_byte?(byte)
        case byte
        when 88, 120 then true
        else false
        end
      end

      def start_sig_or_ts?(byte)
        case byte
        when 83, 115, 84, 116 then true
        else false
        end
      end
    end
  end
end
