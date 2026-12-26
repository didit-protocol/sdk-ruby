# frozen_string_literal: true

require "uri"

module Didit
  # One page of a list (docs/DESIGN.md section 8): the API's +{count, next, previous, results}+.
  #
  #   page = didit.sessions.list(limit: 50)
  #   page.each { |session| ... }               # this page
  #   page.auto_paging_each { |session| ... }   # every page, fetched as needed
  #
  # +total_count+ is the API's +count+ (Enumerable#count counts the items of this page).
  class Page
    include Enumerable

    EMPTY_SEEN = begin
      # @type var empty_seen: Array[untyped]
      empty_seen = []
      empty_seen.freeze
    end
    EMPTY_HISTORY = begin
      # @type var empty_history: Hash[untyped, bool]
      empty_history = {}
      empty_history.freeze
    end
    private_constant :EMPTY_SEEN, :EMPTY_HISTORY

    # @return [Array] the items of this page, typed
    attr_reader :results

    # @api private
    def initialize(client:, prepared:, item:, data:, seen: nil)
      @client = client
      @prepared = prepared
      @item = item
      @data = data.is_a?(Hash) ? data : {}
      list = @data["results"]
      @results = list.is_a?(Array) ? list.map { |value| Model.coerce(value, item) } : []
      @seen = normalize_seen(seen, prepared.uri)
    end

    # @return [Integer, nil] the total number of items across pages
    def total_count
      @data["count"]
    end

    # @return [String, nil]
    def next_url
      link(@data["next"])
    end

    # @return [String, nil]
    def previous_url
      link(@data["previous"])
    end

    # Iterates the items of this page.
    def each(&)
      return enum_for(:each) unless block_given?

      results.each(&)
      self
    end

    def next_page?
      !next_url.nil?
    end

    # Fetches the next page, or returns nil on the last one.
    # @return [Didit::Page, nil]
    def next_page
      resolved = resolve_next(@seen)
      return nil unless resolved

      target, key = resolved
      page = @client.fetch_page(@prepared, target, @item, EMPTY_SEEN)
      page.replace_seen(@seen.merge(key => true).freeze)
      page
    end

    # Iterates every item of every page, fetching pages as needed.
    # @return [Enumerator] without a block
    def auto_paging_each(&block)
      return enum_for(:auto_paging_each) unless block

      # @type var visited: Hash[untyped, bool]
      visited = @seen.dup
      # @type var page: Page[untyped]?
      page = self
      while page
        page.results.each(&block)
        page = page.next_page_for_traversal(visited)
      end
      nil
    end

    # The raw value of any property of the page.
    def [](key)
      @data[key.to_s]
    end

    # @return [Hash{Symbol => Object}]
    def to_h
      Model.symbolize(@data)
    end

    def inspect
      "#<Didit::Page total_count=#{total_count.inspect} results=#{results.size} next=#{next_page?}>"
    end

    # @api private
    def self.normalize(uri)
      uri = uri.dup
      uri.fragment = nil
      # @type var query: Array[[String, String]]
      query = uri.query ? URI.decode_www_form(uri.query).sort : []
      [Internal::Util.origin(uri), uri.path, query]
    end

    protected

    def next_page_for_traversal(visited)
      resolved = resolve_next(visited)
      return nil unless resolved

      target, key = resolved
      page = @client.fetch_page(@prepared, target, @item, EMPTY_SEEN)
      visited[key] = true
      page
    end

    def replace_seen(seen)
      @seen = seen
    end

    private

    def normalize_seen(seen, uri)
      return { Page.normalize(uri) => true }.freeze if seen.nil?
      return seen.frozen? ? seen : seen.dup.freeze if seen.is_a?(Hash)
      return EMPTY_HISTORY if seen.empty?

      # @type var history: Hash[untyped, bool]
      history = {}
      seen.each { |key| history[key] = true }
      history.freeze
    end

    def resolve_next(visited)
      url = next_url
      return nil if url.nil?

      target = resolve(url)
      key = Page.normalize(target)
      if visited.key?(key)
        raise APIResponseValidationError.new(
          "The API returned the pagination link #{Internal::Util.display_url(target)} twice; stopping to avoid " \
          "a loop.", status: 200
        )
      end
      [target, key]
    end

    def link(value)
      value.is_a?(String) && !value.strip.empty? ? value.strip : nil
    end

    def resolve(url)
      target = URI.join(@prepared.uri.to_s, url)
      unless %w[http https].include?(target.scheme) && Internal::Util.origin(target) == @prepared.origin
        raise APIResponseValidationError.new(
          "Refusing to follow a pagination link to another origin (#{Internal::Util.origin(target)}); " \
          "the API key is only sent to #{@prepared.origin}.", status: 200
        )
      end
      target
    rescue URI::Error => e
      raise APIResponseValidationError.new("The API returned an invalid pagination link: #{e.message}", status: 200)
    end
  end
end
