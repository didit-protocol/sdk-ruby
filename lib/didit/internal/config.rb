# frozen_string_literal: true

require "uri"

module Didit
  module Internal
    # The resolved, immutable options of a Didit::Client (docs/DESIGN.md section 6).
    # @api private
    class Config
      DEFAULT_BASE_URL = "https://verification.didit.me"
      DEFAULT_ACCOUNT_BASE_URL = "https://apx.didit.me/auth/v2"
      DEFAULT_TIMEOUT = 60.0
      DEFAULT_MAX_RETRIES = 2
      FIELDS = %i[
        api_key account_token organization_id application_id base_url account_base_url timeout max_retries
        default_headers logger http_client
      ].freeze

      attr_reader(*FIELDS, :base_origin, :account_base_origin, :redact)

      def initialize(**options)
        check_unknown_options(options)
        @api_key, @account_token, @organization_id, @application_id =
          options.values_at(:api_key, :account_token, :organization_id, :application_id).map { |v| present(v) }
        @base_url = Config.check_url(:base_url, options[:base_url] || DEFAULT_BASE_URL)
        @account_base_url = Config.check_url(:account_base_url, options[:account_base_url] || DEFAULT_ACCOUNT_BASE_URL)
        @base_origin = Util.origin(@base_url).freeze
        @account_base_origin = Util.origin(@account_base_url).freeze
        @timeout = Config.check_timeout(options.fetch(:timeout, DEFAULT_TIMEOUT))
        @max_retries = Config.check_max_retries(options.fetch(:max_retries, DEFAULT_MAX_RETRIES))
        @default_headers = check_headers(options[:default_headers] || {})
        @logger = options[:logger]
        @http_client = check_http_client(options[:http_client])
        @redact = redact_secrets(@api_key, @account_token)
        freeze
      end

      # A copy with +changes+ applied; a nil value clears an id or token.
      def merge(changes)
        Config.new(**FIELDS.to_h { |f| [f, public_send(f)] }, **changes)
      end

      def self.check_url(name, url)
        uri = URI(url.to_s)
        unless %w[http https].include?(uri.scheme) && uri.host && !uri.host.empty? && uri.query.nil? &&
               uri.fragment.nil? && uri.userinfo.nil?
          raise ConfigurationError, "#{name} must be an absolute http(s) URL without query or credentials, " \
                                    "got #{url.to_s.inspect}."
        end

        uri.to_s.sub(%r{/+\z}, "").freeze
      rescue URI::InvalidURIError
        raise ConfigurationError, "#{name} must be an absolute http(s) URL, got #{url.to_s.inspect}."
      end

      def self.check_timeout(value)
        unless value.is_a?(Numeric) && value.positive? && value.finite?
          raise ConfigurationError, "timeout must be a positive number of seconds, got #{value.inspect}."
        end

        (_ = value).to_f
      end

      def self.check_max_retries(value)
        unless value.is_a?(Integer) && !value.negative?
          raise ConfigurationError, "max_retries must be an Integer of 0 or more, got #{value.inspect}."
        end

        value
      end

      private

      def check_unknown_options(options)
        unknown = options.keys - FIELDS
        return if unknown.empty?

        raise ConfigurationError, "Unknown client options #{unknown.map(&:inspect).join(", ")}."
      end

      def present(value)
        return nil if value.nil?

        text = value.to_s.strip
        text.empty? ? nil : text.freeze
      end

      def check_headers(headers)
        raise ConfigurationError, "default_headers must be a Hash." unless headers.is_a?(Hash)

        headers.to_h { |k, v| [Headers.snapshot(k), v.nil? ? nil : Headers.snapshot(v)] }.freeze
      end

      def redact_secrets(*values)
        values.compact.uniq.sort_by { |secret| -secret.length }.freeze
      end

      def check_http_client(value)
        return nil if value.nil?
        return value if value.respond_to?(:call)

        raise ConfigurationError, "http_client must respond to call(uri) and return a Net::HTTP."
      end
    end
  end
end
