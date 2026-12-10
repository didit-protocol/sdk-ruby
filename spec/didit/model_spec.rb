# frozen_string_literal: true

RSpec.describe Didit::Model do
  let(:address_class) do
    Class.new(described_class) do
      field :city, "city", :string
    end
  end

  let(:model_class) do
    address = address_class
    Class.new(described_class) do
      field :name, "name", :string
      field :score, "score", :float
      field :created_at, "created_at", :datetime
      field :birthday, "birthday", :date
      field :address, "address", address
      field :tags, "tags", %i[array string]
      field :addresses, "addresses", [:array, address]
      field :by_id, "by_id", [:map, address]
      field :either, "either", [:union, [:integer, address]]
      field :method_, "method", :string
      field :first_name, "firstName", :string
    end
  end

  let(:data) do
    {
      "name" => "Ada", "score" => 87, "created_at" => "2026-01-02T03:04:05.123456Z", "birthday" => "1990-12-31",
      "address" => { "city" => "Madrid" }, "tags" => %w[a b], "addresses" => [{ "city" => "Paris" }],
      "by_id" => { "x" => { "city" => "Rome" } }, "either" => { "city" => "Oslo" }, "method" => "nfc",
      "firstName" => "A", "unknown_new_field" => { "nested" => [1, 2] }
    }
  end

  let(:model) { model_class.new(data) }

  it "converts scalars on access" do
    expect(model.name).to eq("Ada")
    expect(model.score).to eq(87.0)
    expect(model.score).to be_a(Float)
    expect(model.created_at).to eq(Time.utc(2026, 1, 2, 3, 4, 5.123456r))
    expect(model.birthday).to eq(Date.new(1990, 12, 31))
    expect(model.method_).to eq("nfc")
    expect(model.first_name).to eq("A")
  end

  it "converts nested values on access" do
    expect(model.address).to be_a(address_class)
    expect(model.address.city).to eq("Madrid")
    expect(model.tags).to eq(%w[a b])
    expect(model.addresses.map(&:city)).to eq(["Paris"])
    expect(model.by_id["x"].city).to eq("Rome")
    expect(model.either.city).to eq("Oslo")
  end

  it "keeps unknown fields readable" do
    expect(model[:unknown_new_field]).to eq({ "nested" => [1, 2] })
    expect(model["unknown_new_field"]).to eq({ "nested" => [1, 2] })
    expect(model.key?(:unknown_new_field)).to be(true)
    expect(model.key?(:missing)).to be(false)
    expect(model.to_h[:unknown_new_field]).to eq({ nested: [1, 2] })
    expect(JSON.parse(model.to_json)).to eq(data)
    expect(JSON.generate({ "wrapped" => model })).to eq(JSON.generate({ "wrapped" => data }))
  end

  it "never raises on values of the wrong shape" do
    odd = model_class.new("score" => "high", "created_at" => "yesterday", "birthday" => 5, "address" => "Madrid",
                          "tags" => "a", "addresses" => {}, "by_id" => [], "either" => 3.5)
    expect(odd.score).to eq("high")
    expect(odd.created_at).to eq("yesterday")
    expect(odd.birthday).to eq(5)
    expect(odd.address).to eq("Madrid")
    expect(odd.tags).to eq("a")
    expect(odd.addresses).to eq({})
    expect(odd.by_id).to eq([])
    expect(odd.either).to eq(3.5)
    expect(model_class.new({}).name).to be_nil
  end

  it "accepts date-times with a space and keeps unparseable ones" do
    expect(model_class.new("created_at" => "2026-01-02 03:04:05+00:00").created_at).to eq(Time.utc(2026, 1, 2, 3, 4, 5))
  end

  it "supports pattern matching on the typed readers" do
    matched = case model
              in { name: "Ada", address: { city: } } then city
              end
    expect(matched).to eq("Madrid")
    expect(model.deconstruct_keys(nil).keys).to include(:name, :score)
    expect(model.deconstruct_keys(%i[name nope])).to eq({ name: "Ada" })
  end

  it "compares by class and data" do
    expect(model_class.new(data)).to eq(model)
    expect(model_class.new(data).hash).to eq(model.hash)
    expect(model).not_to eq(address_class.new(data))
    expect(model.inspect).to start_with("#<")
  end

  it "accepts symbol keys and freezes its data" do
    built = model_class.new(name: "Bo")
    expect(built.name).to eq("Bo")
    expect(built["name"]).to eq("Bo")
    expect { described_class.new("x") }.to raise_error(ArgumentError)
  end

  it "keeps typed readers usable when a model is frozen before its first field read" do
    frozen_decision = Didit::Types::SessionDecision.new("status" => "Approved").freeze
    expect(frozen_decision.status).to eq("Approved")

    frozen_model = model_class.new(data).freeze
    expect(frozen_model.name).to eq("Ada")
    expect(frozen_model.score).to eq(87.0)
    expect(frozen_model.address.city).to eq("Madrid")
    expect(frozen_model.deconstruct_keys(%i[name score])).to eq({ name: "Ada", score: 87.0 })

    partially_cached = model_class.new(data)
    expect(partially_cached.name).to eq("Ada")
    partially_cached.freeze
    expect(partially_cached.name).to eq("Ada")
    expect(partially_cached.score).to eq(87.0)
  end

  it "keeps cache entries created while another field is coercing" do
    started = Queue.new
    resume = Queue.new
    slow_address = Class.new(described_class) do
      field :city, "city", :string

      define_method(:initialize) do |raw = {}|
        started << true
        resume.pop
        super(raw)
      end
    end
    concurrent_class = Class.new(described_class) do
      field :address, "address", slow_address
      field :tags, "tags", %i[array string]
    end
    instance = concurrent_class.new("address" => { "city" => "Madrid" }, "tags" => %w[a b])

    reader = Thread.new { instance.address }
    started.pop
    tags = instance.tags
    tags << "c"
    resume << true
    address = reader.value

    expect(address.city).to eq("Madrid")
    expect(instance.tags).to equal(tags)
    expect(instance.tags).to eq(%w[a b c])
    expect(instance.address).to equal(address)
  end

  it "keeps the winning cached entry when two threads coerce the same field concurrently" do
    started = Queue.new
    resume = Queue.new
    gated = true
    slow_item = Class.new(described_class) do
      field :city, "city", :string

      define_method(:initialize) do |raw = {}|
        if gated
          gated = false
          started << true
          resume.pop
        end
        super(raw)
      end
    end
    concurrent_class = Class.new(described_class) do
      field :addresses, "addresses", [:array, slow_item]
    end
    instance = concurrent_class.new("addresses" => [{ "city" => "Paris" }])

    reader = Thread.new { instance.addresses }
    started.pop
    first = instance.addresses
    first << slow_item.new("city" => "Lyon")
    resume << true
    second = reader.value

    expect(second).to equal(first)
    expect(instance.addresses).to equal(first)
    expect(instance.addresses.map(&:city)).to eq(%w[Paris Lyon])
  end

  it "synchronizes cache insertion so concurrent post-coercion readers receive the winning array" do
    slow_item = Class.new(described_class) do
      field :city, "city", :string
      define_method(:initialize) do |raw = {}|
        if (gate = Thread.current[:didit_gate])
          Thread.current[:didit_gate] = nil
          gate[0] << true
          gate[1].pop
        end
        super(raw)
      end
    end
    concurrent_class = Class.new(described_class) { field :addresses, "addresses", [:array, slow_item] }
    instance = concurrent_class.new("addresses" => [{ "city" => "Paris" }])
    first, second = race_cache_store(instance)
    first << slow_item.new("city" => "Lyon")

    expect(second).to equal(first)
    expect(instance.addresses).to equal(first)
    expect(instance.addresses.map(&:city)).to eq(%w[Paris Lyon])
  end

  it "does not share a mutable cache across dup or frozen clone" do
    first = model.tags
    copied = model.dup
    frozen_copy = model.clone(freeze: true)
    first << "c"

    expect(copied.tags).to eq(%w[a b])
    expect(copied.tags).not_to equal(first)
    expect(frozen_copy.tags).to eq(%w[a b])
  end

  def spawn_gated_reader(instance)
    ready = Queue.new
    go = Queue.new
    thread = Thread.new do
      Thread.current[:didit_gate] = [ready, go]
      instance.addresses
    end
    ready.pop
    [thread, go]
  end

  def pause_before_cache_store(thread, at_store, resume_store)
    model_path = described_class.instance_method(:initialize).source_location.first
    TracePoint.new(:c_call) do |trace|
      next unless Thread.current.equal?(thread) && trace.path == model_path &&
                  trace.defined_class == Hash && trace.method_id == :[]=

      trace.disable
      at_store << true
      resume_store.pop
    end
  end

  def race_cache_store(instance)
    thread_a, a_go = spawn_gated_reader(instance)
    thread_b, b_go = spawn_gated_reader(instance)
    at_store = Queue.new
    resume_store = Queue.new
    trace = pause_before_cache_store(thread_a, at_store, resume_store)
    trace.enable
    a_go << true
    at_store.pop
    b_go << true
    wait_for_blocked_or_done(thread_b)
    resume_store << true
    [thread_a.value, thread_b.value]
  ensure
    trace&.disable
  end

  def wait_for_blocked_or_done(thread)
    deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 0.1
    Thread.pass while thread.alive? && thread.status != "sleep" &&
                      Process.clock_gettime(Process::CLOCK_MONOTONIC) < deadline
  end

  it "inherits fields from parent classes" do
    child = Class.new(model_class) { field :extra, "extra", :integer }
    expect(child.fields.keys).to include(:name, :extra)
    expect(model_class.fields.keys).not_to include(:extra)
  end

  it "resolves type names under Didit::Types" do
    value = described_class.coerce({ "session_id" => "s" }, "SessionDecision")
    expect(value).to be_a(Didit::Types::SessionDecision)
    expect(described_class.from_json({ "a" => 1 })).to be_a(described_class)
    expect(described_class.from_json([1])).to eq([1])
  end

  it "makes enums open: known values are frozen string constants and others pass through" do
    expect(Didit::Types::SessionDecisionStatus::APPROVED).to eq("Approved")
    expect(Didit::Types::SessionDecisionStatus::VALUES).to include("Approved", "Declined")
    expect(Didit::Types::SessionDecisionStatus::VALUES).to be_frozen
    decision = Didit::Types::SessionDecision.new("status" => "Some Future Status")
    expect(decision.status).to eq("Some Future Status")
  end
end
