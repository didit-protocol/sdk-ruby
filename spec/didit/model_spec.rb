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
          gate[0].call
          gate[1].call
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

  it "returns the winning cached entry when another thread caches, edits, and freezes during coercion" do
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
    concurrent_class = Class.new(described_class) { field :addresses, "addresses", [:array, slow_item] }
    instance = concurrent_class.new("addresses" => [{ "city" => "Paris" }])

    reader = Thread.new { instance.addresses }
    started.pop
    winner = instance.addresses
    winner << slow_item.new("city" => "Lyon")
    instance.freeze
    resume << true
    second = reader.value

    expect(instance).to be_frozen
    expect(second).to equal(winner)
    expect(second.map(&:city)).to eq(%w[Paris Lyon])
    expect(instance.addresses).to equal(winner)
  end

  it "returns the coerced value without caching when frozen during coercion with no winning entry" do
    started = Queue.new
    resume = Queue.new
    slow_item = Class.new(described_class) do
      field :city, "city", :string
      define_method(:initialize) do |raw = {}|
        if Thread.current[:didit_freeze_gate]
          Thread.current[:didit_freeze_gate] = nil
          started << true
          resume.pop
        end
        super(raw)
      end
    end
    concurrent_class = Class.new(described_class) { field :addresses, "addresses", [:array, slow_item] }
    instance = concurrent_class.new("addresses" => [{ "city" => "Paris" }])

    reader = Thread.new do
      Thread.current[:didit_freeze_gate] = true
      instance.addresses
    end
    started.pop
    instance.freeze
    resume << true
    result = reader.value

    expect(result.map(&:city)).to eq(["Paris"])
    expect(instance.addresses).not_to equal(result)
  end

  it "preserves existing field edits across dup and clone while keeping containers independent" do
    first = model.tags
    first << "before"
    copied = model.dup
    cloned = model.clone
    frozen_copy = model.clone(freeze: true)
    first << "after"
    copied.tags << "copy_only"

    expect(copied.tags).to eq(%w[a b before copy_only])
    expect(copied.tags).not_to equal(first)
    expect(cloned.tags).to eq(%w[a b before])
    expect(cloned.tags).not_to equal(first)
    expect(frozen_copy.tags).to eq(%w[a b before])
    expect(frozen_copy.tags).not_to equal(first)
    expect(frozen_copy).to be_frozen
  end

  it "preserves nested map and model edits across dup and frozen-source clone independently" do
    nested_class = Class.new(described_class) { field :tags, "tags", %i[array string] }
    parent_class = Class.new(described_class) do
      field :by_id, "by_id", [:map, nested_class]
      field :child, "child", nested_class
    end
    parent = parent_class.new("by_id" => { "x" => { "tags" => ["m"] } }, "child" => { "tags" => ["n"] })
    parent.by_id["x"].tags << "m_before"
    parent.by_id["y"] = nested_class.new("tags" => ["p"])
    parent.child.tags << "n_before"
    parent.freeze

    copied = parent.dup
    cloned = parent.clone
    parent.by_id["x"].tags << "m_after"
    parent.by_id["z"] = nested_class.new("tags" => ["q"])
    parent.child.tags << "n_after"

    expect(copied.by_id.keys).to eq(%w[x y])
    expect(copied.by_id["x"].tags).to eq(%w[m m_before])
    expect(copied.child.tags).to eq(%w[n n_before])
    expect(cloned).to be_frozen
    expect(cloned.by_id["x"].tags).to eq(%w[m m_before])
    expect(cloned.child.tags).to eq(%w[n n_before])
  end

  def new_signal
    [Mutex.new, ConditionVariable.new, false]
  end

  def fire_signal(signal)
    mutex, cond = signal
    mutex.synchronize do
      signal[2] = true
      cond.broadcast
    end
  end

  def await_signal(signal, message, timeout: 5.0)
    mutex, cond = signal
    deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + timeout
    mutex.synchronize do
      until signal[2]
        remaining = deadline - Process.clock_gettime(Process::CLOCK_MONOTONIC)
        raise message if remaining <= 0

        cond.wait(mutex, remaining)
      end
    end
  end

  def spawn_gated_reader(instance)
    ready = new_signal
    go = new_signal
    thread = Thread.new do
      Thread.current[:didit_gate] = [
        -> { fire_signal(ready) },
        -> { await_signal(go, "timed out waiting at coercion gate") }
      ]
      instance.addresses
    end
    await_signal(ready, "reader did not reach coercion gate")
    [thread, go]
  end

  # Ruby 4.0 implements Mutex#synchronize in Ruby (a :call event, not :c_call).
  def traced_path(trace)
    trace.event == :call ? caller_locations(2, 1).first.path : trace.path
  end

  def store_entry_event?(trace)
    (trace.defined_class == Thread::Mutex && trace.method_id == :synchronize) ||
      (trace.defined_class == Hash && trace.method_id == :[]=)
  end

  def pause_on_cache_race(thread_a, thread_b, signals)
    model_path = described_class.instance_method(:initialize).source_location.first
    a_paused = false
    b_reached = false
    TracePoint.new(:c_call, :call) do |trace|
      next unless traced_path(trace) == model_path

      if !a_paused && Thread.current.equal?(thread_a) &&
         trace.defined_class == Hash && trace.method_id == :[]=
        a_paused = true
        fire_signal(signals[:a_at_store])
        await_signal(signals[:resume_a], "timed out waiting to resume first reader")
      elsif !b_reached && Thread.current.equal?(thread_b) && store_entry_event?(trace)
        b_reached = true
        trace.disable
        fire_signal(signals[:b_at_store])
      end
    end
  end

  def race_cache_store(instance)
    thread_a, a_go = spawn_gated_reader(instance)
    thread_b, b_go = spawn_gated_reader(instance)
    signals = { a_at_store: new_signal, b_at_store: new_signal, resume_a: new_signal }
    trace = pause_on_cache_race(thread_a, thread_b, signals)
    trace.enable
    fire_signal(a_go)
    await_signal(signals[:a_at_store], "first reader did not reach cache store")
    fire_signal(b_go)
    await_signal(signals[:b_at_store], "second reader did not reach cache store")
    wait_for_blocked_or_done(thread_b)
    fire_signal(signals[:resume_a])
    [thread_a.value, thread_b.value]
  ensure
    trace&.disable
    [a_go, b_go, signals&.fetch(:resume_a, nil)].each { |sig| fire_signal(sig) if sig }
  end

  def wait_for_blocked_or_done(thread, timeout: 5.0)
    deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + timeout
    while thread.alive? && thread.status != "sleep"
      if Process.clock_gettime(Process::CLOCK_MONOTONIC) >= deadline
        raise "second reader did not block on cache lock or finish"
      end

      Thread.pass
    end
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
