# frozen_string_literal: true

require "date"
require "json"
require "time"

module Didit
  # Base class of every response type.
  #
  # A model wraps the JSON object the API returned. Typed readers convert values
  # on access (nested objects become models, date-times become +Time+) and never
  # raise: a value that does not have the documented shape is returned as is.
  # Fields the SDK does not know yet stay readable with {#[]} and {#to_h}.
  #
  # Field types are written as +:string+, +:integer+, +:float+, +:boolean+,
  # +:datetime+, +:date+, +:any+, a model class (or its name under +Didit::Types+),
  # +[:array, type]+, +[:map, type]+ or +[:union, [type, ...]]+ (the first type that fits the value).
  class Model
    CACHE_LOCK_STRIPES = 64
    CACHE_LOCKS = Array.new(CACHE_LOCK_STRIPES) { Mutex.new }.freeze
    CACHE_MISS = Object.new.freeze
    private_constant :CACHE_LOCK_STRIPES, :CACHE_LOCKS, :CACHE_MISS

    class << self
      # The typed fields of this class and its ancestors: reader name => [JSON name, type].
      #
      # @return [Hash{Symbol => Array}]
      def fields
        @fields ||= begin
          parent = superclass
          parent.is_a?(Class) && parent < Model ? Model.fields_of(parent) : {}
        end
      end

      # @api private
      def fields_of(klass)
        # @type var klass: singleton(Model)
        klass.fields.dup
      end

      # Declares a typed reader +name+ for the JSON property +wire+.
      #
      # @return [void]
      def field(name, wire, type = :any)
        fields[name] = [wire, type]
        define_method(name) do
          # @type self: Didit::Model
          read_field(name)
        end
      end

      # Builds an instance from a parsed JSON value; anything but an object is returned unchanged.
      def from_json(value)
        value.is_a?(Hash) ? new(value) : value
      end

      # Converts a parsed JSON +value+ to +type+, leniently.
      def coerce(value, type)
        coerce_value(value, type, own: false)
      end

      # Like {.coerce}, for a freshly parsed response body that no caller holds yet:
      # freezes hashes only when they become a model's backing data.
      #
      # @api private
      def coerce_owned(value, type)
        coerce_value(value, type, own: true)
      end

      # Copies a model's snapshotted field cache so existing edits survive dup/clone
      # while mutable containers remain independent of the source model.
      #
      # @api private
      def copy_cache(snapshot, source, target)
        return nil unless snapshot

        # @type var seen: Hash[untyped, untyped]
        seen = {}
        seen.compare_by_identity
        seen[source] = target
        snapshot.transform_values { |value| copy_cached_value(value, seen) }
      end

      private

      def coerce_value(value, type, own:)
        return value if value.nil?

        case type
        when Array then coerce_container(value, type, own: own)
        when :float then value.is_a?(Integer) ? value.to_f : value
        when :datetime then parse_time(value)
        when :date then parse_date(value)
        when Symbol then value
        else coerce_model(value, type, own: own)
        end
      end

      def coerce_container(value, type, own: false)
        kind, inner = type
        if kind == :union
          member = inner.find { |m| fits?(value, m) }
          member ? coerce_value(value, member, own: own) : value
        elsif kind == :array && value.is_a?(Array)
          value.map { |item| coerce_value(item, inner, own: own) }
        elsif kind == :map && value.is_a?(Hash)
          value.transform_values { |item| coerce_value(item, inner, own: own) }
        else
          value
        end
      end

      # Whether +value+ has the JSON shape of +type+ (for unions).
      def fits?(value, type)
        case value
        when Hash then type.is_a?(String) || type.is_a?(Class) || (type.is_a?(Array) && type.first == :map)
        when Array then type.is_a?(Array) && type.first == :array
        when String then %i[string datetime date].include?(type)
        when Integer then %i[integer float].include?(type)
        when Float then type == :float
        when true, false then type == :boolean
        else false
        end
      end

      def coerce_model(value, type, own: false)
        klass = type.is_a?(String) ? Didit::Types.const_get(type, false) : type
        return value unless value.is_a?(Hash) && klass.is_a?(Class) && klass <= Model

        value.freeze if own
        klass.new(value)
      end

      def parse_time(value)
        return value unless value.is_a?(String)

        Time.iso8601(value.sub(" ", "T"))
      rescue ArgumentError
        value
      end

      def parse_date(value)
        return value unless value.is_a?(String)

        Date.iso8601(value)
      rescue ArgumentError
        value
      end

      def copy_cached_value(value, seen)
        return seen[value] if seen.key?(value)

        case value
        when Array then copy_cached_array(value, seen)
        when Hash then copy_cached_hash(value, seen)
        when Model then seen[value] = value.frozen? ? value.clone(freeze: true) : value.dup
        when String then value.frozen? ? value : value.dup
        else value
        end
      end

      def copy_cached_array(value, seen)
        # @type var copy: Array[untyped]
        copy = []
        seen[value] = copy
        value.each { |item| copy << copy_cached_value(item, seen) }
        value.frozen? ? copy.freeze : copy
      end

      def copy_cached_hash(value, seen)
        # @type var copy: Hash[untyped, untyped]
        copy = {}
        seen[value] = copy
        value.each { |key, item| copy[copy_cached_value(key, seen)] = copy_cached_value(item, seen) }
        value.frozen? ? copy.freeze : copy
      end
    end

    # @param data [Hash] the JSON object, as parsed (string keys); symbol keys are accepted too
    def initialize(data = {})
      raise ArgumentError, "#{self.class.name} needs a Hash, got #{data.class}" unless data.is_a?(Hash)

      all_strings = true
      data.each_key do |key|
        next if key.is_a?(String)

        all_strings = false
        break
      end
      # @type var normalized: Hash[String, untyped]
      normalized = if all_strings
                     data.frozen? ? (_ = data) : (_ = data.dup.freeze)
                   else
                     data.transform_keys(&:to_s).freeze
                   end
      @data = normalized
      @cache = nil
    end

    # The raw JSON value of any property, known to the SDK or not.
    #
    # @param key [String, Symbol] the property name as the API sends it
    def [](key)
      @data[key.to_s]
    end

    # Whether the API sent the property (also when its value is +null+).
    def key?(key)
      @data.key?(key.to_s)
    end

    # The JSON object as a Hash with symbol keys, nested objects included.
    #
    # @return [Hash{Symbol => Object}]
    def to_h
      Model.symbolize(@data)
    end

    # @return [String] the JSON object, unchanged
    def to_json(*args)
      JSON.generate(@data, args.first)
    end

    # Pattern matching on the typed readers: +in {status: "Approved"}+.
    def deconstruct_keys(keys)
      fields = self.class.fields
      # @type var out: Hash[Symbol, untyped]
      out = {}
      (keys || fields.keys).each { |name| out[name] = public_send(name) if fields.key?(name) }
      out
    end

    def ==(other)
      other.class == self.class && other.raw_data == @data
    end
    alias eql? ==

    def hash
      [self.class, @data].hash
    end

    def inspect
      "#<#{self.class.name} #{@data.inspect}>"
    end
    alias to_s inspect

    def freeze
      cache_lock.synchronize { super }
    end

    # @api private
    def self.symbolize(value)
      case value
      when Hash then value.to_h { |k, v| [k.to_sym, symbolize(v)] }
      when Array then value.map { |v| symbolize(v) }
      else value
      end
    end

    protected

    # @api private
    def raw_data
      @data
    end

    # @api private
    def cache_snapshot
      cache_lock.synchronize { @cache&.dup }
    end

    private

    def initialize_copy(other)
      super
      @cache = Model.copy_cache(other.cache_snapshot, other, self)
    end

    def cache_lock
      CACHE_LOCKS.fetch(object_id & (CACHE_LOCK_STRIPES - 1))
    end

    def read_field(name)
      cached = read_cached_field(name)
      return cached unless cached.equal?(CACHE_MISS)

      wire, type = self.class.fields.fetch(name)
      value = Model.coerce(@data[wire], type)
      store_cached_field(name, value)
    end

    def read_cached_field(name)
      cache_lock.synchronize do
        cache = @cache
        cache ? cache.fetch(name, CACHE_MISS) : CACHE_MISS
      end
    end

    def store_cached_field(name, value)
      cache_lock.synchronize do
        cache = @cache
        if cache
          existing = cache.fetch(name, CACHE_MISS)
          next existing unless existing.equal?(CACHE_MISS)
        end
        next value if frozen?

        cache ||= (@cache = {}) # : Hash[Symbol, untyped]
        cache[name] = value unless cache.frozen?
        value
      end
    end
  end
end
