# frozen_string_literal: true

require_relative "webhooks_helper"

module WebhookSpecs
  RSpec.describe "Didit::Webhooks events" do
    include WebhookSpecs

    def parse(**fields)
      Didit::Webhooks.parse_event(payload(**fields))
    end

    def types_available?
      Didit::Types.const_get(:SessionDecision, false)
      true
    rescue NameError, LoadError
      false
    end

    {
      "status.updated" => [Didit::Webhooks::StatusUpdatedEvent, { session_kind: "user", workflow_version: 2 }],
      "data.updated" => [Didit::Webhooks::DataUpdatedEvent, { business_session_id: "b-1", session_kind: "business" }],
      "user.status.updated" => [Didit::Webhooks::UserStatusUpdatedEvent, { vendor_user_id: "u-1", status: "ACTIVE" }],
      "user.data.updated" => [Didit::Webhooks::UserDataUpdatedEvent, { vendor_data: "customer-1" }],
      "business.status.updated" => [Didit::Webhooks::BusinessStatusUpdatedEvent, { vendor_business_id: "b-1" }],
      "business.data.updated" => [Didit::Webhooks::BusinessDataUpdatedEvent, { status: "FLAGGED" }],
      "activity.created" => [Didit::Webhooks::ActivityCreatedEvent, {}],
      "transaction.created" => [Didit::Webhooks::TransactionCreatedEvent, { amount: "10.00", txn_id: "t-1" }],
      "transaction.status.updated" => [Didit::Webhooks::TransactionStatusUpdatedEvent, { severity: "LOW" }],
      "travel_rule.status.updated" => [Didit::Webhooks::TravelRuleStatusUpdatedEvent, { rail: "TRP" }],
      "wallet.alert.triggered" => [Didit::Webhooks::WalletAlertTriggeredEvent, { risk_score: 92 }],
      "workflow.compliance_changed" => [Didit::Webhooks::WorkflowComplianceChangedEvent, { workflow_id: "w-1" }],
      "kyb.registry_search.resolved" => [Didit::Webhooks::KybRegistrySearchResolvedEvent, { request_id: "r-1" }]
    }.each do |type, (klass, fields)|
      it "reads #{type} as #{klass.name.split("::").last}" do
        event = parse(webhook_type: type, **fields)
        expect(event).to be_an_instance_of(klass)
        expect(event).to be_a(Didit::Webhooks::Event).and(be_a(Didit::Model))
        expect(event).to have_attributes(webhook_type: type, **fields)
        expect(klass::WEBHOOK_TYPE).to eq(type)
        expect(Didit::Webhooks::EVENT_CLASSES[type]).to eq(klass)
      end
    end

    def self.bank_recordings
      @bank_recordings ||= JSON.parse(File.read(File.join(__dir__, "fixtures/bank_deliveries.json")))
    end

    it "covers every registered Bank event with a recorded delivery" do
      types = self.class.bank_recordings.fetch("deliveries").map do |record|
        JSON.parse(record.fetch("body")).fetch("webhook_type")
      end
      expect(types.uniq).to match_array(Didit::Webhooks::EVENT_CLASSES.keys.grep(/\Abank\./))
    end

    bank_recordings.fetch("deliveries").each_with_index do |record, index|
      it "authenticates the recorded #{JSON.parse(record.fetch("body")).fetch("webhook_type")} (delivery #{index}) " \
         "and reads its fields" do
        body = JSON.parse(record.fetch("body"))
        type = body.fetch("webhook_type")
        event = Didit::Client.new.webhooks.verify(record.fetch("body"), record.fetch("headers"),
                                                  self.class.bank_recordings.fetch("secret"), now: record.fetch("now"))
        klass = Didit::Webhooks.const_get("#{type.split(/[._]/).map(&:capitalize).join}Event", false)
        expect(event).to be_an_instance_of(klass)
        expect(event.verified_by).to eq("X-Signature")
        expect(event.webhook_type).to eq(type)

        fields = body.except("data").merge(body.fetch("data", {}))
        fields.each do |name, value|
          expected = value.is_a?(String) && value.match?(/\A\d{4}-\d{2}-\d{2}T/) ? Time.iso8601(value) : value
          expect(event.public_send(name)).to eq(expected)
          expect(event.deconstruct_keys([name.to_sym])).to eq(name.to_sym => expected)
        end
        expect(event.data).to be_a(Didit::Webhooks::BankLinkEventData) if body.key?("data")
      end
    end

    def bank_event(type)
      record = self.class.bank_recordings.fetch("deliveries").find do |candidate|
        body = JSON.parse(candidate.fetch("body"))
        body.fetch("webhook_type") == type && yield(body)
      end
      Didit::Webhooks.parse_event(JSON.parse(record.fetch("body")))
    end

    it "reads renews_connection_id and correlates a link to its connection in both shapes" do
      target = "cccccccc-0000-4000-8000-000000000001"
      before = bank_event("bank.link.expired") { |body| body["data"].key?("renews_connection_id") }
      expect(before).to have_attributes(connection_id: nil, renews_connection_id: target)
      completed = bank_event("bank.link.completed") { |body| body["data"].key?("renews_connection_id") }
      expect(completed).to have_attributes(connection_id: target, renews_connection_id: target)
      older = bank_event("bank.link.failed") { |body| body["data"]["connection_id"] }
      expect(older).to have_attributes(connection_id: target, renews_connection_id: nil)
      expect(older.deconstruct_keys([:renews_connection_id])).to eq(renews_connection_id: nil)
      [before, completed, older].each do |event|
        expect(event.renews_connection_id || event.connection_id).to eq(target)
      end
    end

    describe "connection_ids" do
      let(:ids) { %w[cccccccc-0000-4000-8000-000000000001 cccccccc-0000-4000-8000-000000000002] }

      def link_event(type, data)
        Didit::Webhooks.parse_event(
          "event_id" => "7c9e6679-7425-40de-944b-e07fc1f90ae7", "webhook_type" => type, "environment" => "live",
          "data" => { "link_id" => "bbbbbbbb-0000-4000-8000-00000000000b" }.merge(data)
        )
      end

      it "reads every connection in order, [] when the link did not complete, nil on older events" do
        event = link_event("bank.link.completed", "connection_id" => ids[0], "connection_ids" => ids)
        expect([event.connection_ids, event.data.connection_ids]).to eq([ids, ids])
        ended = %w[cancelled expired failed].map { |t| link_event("bank.link.#{t}", "connection_ids" => []) }
        expect(ended.map(&:connection_ids)).to all(eq([]))
        expect(link_event("bank.link.completed", "connection_id" => ids[0]).connection_ids).to be_nil
      end
    end

    it "reads renews_connection_id as nil on a link event stored before the field existed" do
      event = bank_event("bank.link.cancelled") { |body| !body["data"].key?("renews_connection_id") }
      expect(event.data.renews_connection_id).to be_nil
      expect(event.renews_connection_id).to be_nil
      expect(event.deconstruct_keys(nil)).to include(renews_connection_id: nil)
    end

    it "decodes both shapes of bank.connection.updated" do
      revoking = bank_event("bank.connection.updated") { |body| body.key?("revocation_status") }
      expect(revoking).to have_attributes(revocation_status: "pending", status_reason: nil, ends_at: nil)
      suspended = bank_event("bank.connection.updated") { |body| body["status_reason"] }
      expect(suspended).to have_attributes(revocation_status: nil, status_reason: "insufficient_balance",
                                           ends_at: Time.iso8601("2026-12-01T00:00:00Z"))
      active = bank_event("bank.connection.updated") { |body| body.key?("ends_at") && body["ends_at"].nil? }
      expect(active).to have_attributes(revocation_status: nil, status_reason: nil, ends_at: nil)
      expect(active.deconstruct_keys(%i[status_reason ends_at])).to eq(status_reason: nil, ends_at: nil)
    end

    it "reads a bank.connection.revoked that Didit ended because the month was not paid" do
      event = bank_event("bank.connection.revoked") { |body| body["ended_by"] == "system" }
      expect(event).to have_attributes(ended_by: "system", status_reason: "unpaid")
    end

    it "can match envelope and link fields when link data has an unexpected shape" do
      event = parse(webhook_type: "bank.link.failed", data: [])
      allow(event).to receive(:link_id).and_call_original
      expect(event.deconstruct_keys([:event_id])).to eq(event_id: event.event_id)
      expect(event.deconstruct_keys([:status])).to eq(status: nil)
      expect(event[:data]).to eq([])
      expect(event).not_to have_received(:link_id)
    end

    it "has a class for every webhook type of DESIGN.md section 9.4" do
      expect(Didit::Webhooks::EVENT_CLASSES.keys).to contain_exactly(
        "status.updated", "data.updated", "user.status.updated", "user.data.updated", "business.status.updated",
        "business.data.updated", "activity.created", "transaction.created", "transaction.status.updated",
        "travel_rule.status.updated", "wallet.alert.triggered", "workflow.compliance_changed",
        "kyb.registry_search.resolved",
        "bank.link.completed", "bank.link.cancelled", "bank.link.expired", "bank.link.failed",
        "bank.connection.created", "bank.connection.updated", "bank.connection.consent_expiring",
        "bank.connection.renewal_required", "bank.connection.renewed", "bank.connection.revoked",
        "bank.connection.deleted", "bank.connection.history_complete", "bank.data.updated",
        "bank.sync.completed", "bank.sync.failed", "bank.sync.recovered"
      )
    end

    it "reads the envelope on every event" do
      event = parse(webhook_type: "user.status.updated", environment: "live")
      expect(event).to have_attributes(
        event_id: "7c9e6679-7425-40de-944b-e07fc1f90ae7", timestamp: NOW, created_at: NOW,
        application_id: "0b5e8d2c-1f4a-4c3b-9d6e-2a7f8c1b3e5d", environment: "live"
      )
    end

    it "reads the session fields" do
      fields = { session_id: "s-1", business_session_id: nil, session_kind: "user", status: "Resubmitted",
                 workflow_id: "w-1", workflow_version: 4, vendor_data: "user-1", metadata: { "a" => [1] },
                 resubmit_info: { "steps" => ["ID_VERIFICATION"] } }
      expect(parse(**fields)).to have_attributes(**fields)
    end

    it "keeps the decision readable, and typed once the generated types are loaded" do
      decision = { "session_id" => "s-1", "status" => "Approved", "id_verifications" => [] }
      event = parse(decision: decision)
      expect(event[:decision]).to eq(decision)
      expect(event.to_h[:decision]).to eq({ session_id: "s-1", status: "Approved", id_verifications: [] })
      skip "Didit::Types is not generated yet" unless types_available?

      expect(event.decision).to be_a(Didit::Types::SessionDecision)
      expect(event.decision[:status]).to eq("Approved")
    end

    it "reads the transaction fields with the spec's types" do
      event = parse(webhook_type: "transaction.created", transaction_id: "t-1", score: 12, amount: "1500.00",
                    currency: "EUR", direction: "outbound", action_required: false)
      expect(event).to have_attributes(transaction_id: "t-1", score: 12.0, amount: "1500.00", currency: "EUR",
                                       direction: "outbound", action_required: false)
      expect(event.score).to be_a(Float)
    end

    it "reads the Travel Rule fields" do
      event = parse(webhook_type: "travel_rule.status.updated", transaction_id: "t-1", txn_id: "x-1",
                    travel_rule_status: "COMPLETED", rail: "TRP", direction: "inbound")
      expect(event).to have_attributes(transaction_id: "t-1", txn_id: "x-1", travel_rule_status: "COMPLETED",
                                       rail: "TRP", direction: "inbound")
    end

    describe "the KYB registry search callback" do
      let(:callback) do
        { "event_id" => "e-1", "event_type" => "kyb.registry_search.resolved", "request_id" => "r-1",
          "vendor_data" => "company-1", "metadata" => { "a" => 1 }, "search_status" => "resolved",
          "search_resolved" => true, "kyb_registry" => { "companies" => [{ "name" => "Tesco PLC" }] },
          "timestamp" => NOW, "created_at" => NOW }
      end

      it "is read from event_type with parse_event, unverified" do
        event = Didit::Webhooks.parse_event(callback)
        expect(event).to be_a(Didit::Webhooks::KybRegistrySearchResolvedEvent)
        expect(event).to have_attributes(webhook_type: "kyb.registry_search.resolved", request_id: "r-1",
                                         search_status: "resolved", search_resolved: true, vendor_data: "company-1",
                                         metadata: { "a" => 1 }, verified_by: nil, body_authenticated?: false)
        expect(event.kyb_registry["companies"].first["name"]).to eq("Tesco PLC")
      end

      it "is rejected by verify, because Didit sends it unsigned" do
        hdrs = { "X-Didit-Unsigned-Callback" => "true", "Content-Type" => "application/json" }
        expect { Didit::Webhooks.verify(JSON.generate(callback), hdrs, SECRET, now: NOW) }
          .to raise_error(verification_error(:missing_signature))
      end
    end

    describe "UnknownEvent" do
      ["auth.user.created", "transaction_rule_suggestions.created", "status.updated.v9", ""].each do |type|
        it "keeps a #{type.inspect} payload whole" do
          event = parse(webhook_type: type, suggestions: [{ "rule" => "r" }])
          expect(event).to be_an_instance_of(Didit::Webhooks::UnknownEvent)
          expect(event.webhook_type).to eq(type)
          expect(event[:suggestions]).to eq([{ "rule" => "r" }])
          expected = payload(webhook_type: type, suggestions: [{ "rule" => "r" }])
          expect(event.to_h).to eq(Didit::Model.symbolize(expected))
          expect(event.event_id).to eq("7c9e6679-7425-40de-944b-e07fc1f90ae7")
        end
      end

      it "is used when there is no type at all" do
        event = Didit::Webhooks.parse_event(payload.except("webhook_type"))
        expect(event).to be_an_instance_of(Didit::Webhooks::UnknownEvent)
        expect(event.webhook_type).to be_nil
      end
    end

    it "falls back to event_type when webhook_type is missing or not a String" do
      expect(parse(webhook_type: 5, event_type: "user.data.updated")).to be_a(Didit::Webhooks::UserDataUpdatedEvent)
      expect(parse(webhook_type: 5, event_type: "user.data.updated").webhook_type).to eq("user.data.updated")
      expect(parse(webhook_type: 5).webhook_type).to eq(5)
      expect(parse(webhook_type: "data.updated", event_type: "user.data.updated"))
        .to be_a(Didit::Webhooks::DataUpdatedEvent)
    end

    it "reads Symbol keys, keeps unknown fields and never raises on unexpected shapes" do
      data = Didit::Model.symbolize(payload(status: %w[not a string], extra: { "a" => 1 }))
      event = Didit::Webhooks.parse_event(data)
      expect(event).to be_a(Didit::Webhooks::StatusUpdatedEvent)
      expect(event.status).to eq(%w[not a string])
      expect(event[:extra]).to eq({ a: 1 })
      expect(event.key?(:extra)).to be(true)
    end

    it "supports pattern matching on the typed fields" do
      matched =
        case parse(status: "Approved")
        in Didit::Webhooks::StatusUpdatedEvent(status: "Approved", session_id:) then session_id
        in Didit::Webhooks::Event then nil
        end
      expect(matched).to eq("11111111-2222-3333-4444-555555555555")
      callback = { "event_type" => "kyb.registry_search.resolved", "search_resolved" => true }
      event = Didit::Webhooks.parse_event(callback)
      resolved = (event in { webhook_type: "kyb.registry_search.resolved", search_resolved: true })
      expect(resolved).to be(true)
    end

    it "dispatches mixed string/symbol discriminators consistently with webhook_type" do
      mixed = { "webhook_type" => "status.updated", webhook_type: "data.updated", "timestamp" => NOW }
      event = Didit::Webhooks.parse_event(mixed)
      expect(event).to be_an_instance_of(Didit::Webhooks::DataUpdatedEvent)
      expect(event.webhook_type).to eq("data.updated")
      expect(mixed).not_to be_frozen

      reversed = { webhook_type: "status.updated", "webhook_type" => "data.updated", "timestamp" => NOW }
      reversed_event = Didit::Webhooks.parse_event(reversed)
      expect(reversed_event).to be_an_instance_of(Didit::Webhooks::DataUpdatedEvent)
      expect(reversed_event.webhook_type).to eq("data.updated")

      fallback = { "event_type" => "user.status.updated", event_type: "kyb.registry_search.resolved" }
      fallback_event = Didit::Webhooks.parse_event(fallback)
      expect(fallback_event).to be_an_instance_of(Didit::Webhooks::KybRegistrySearchResolvedEvent)
      expect(fallback_event.webhook_type).to eq("kyb.registry_search.resolved")
    end

    it "parse_event needs a Hash and does not freeze it" do
      expect { Didit::Webhooks.parse_event("{}") }.to raise_error(ArgumentError, /Hash/)
      data = payload
      Didit::Webhooks.parse_event(data)
      expect(data).not_to be_frozen
    end

    it "reports which header verified a delivery" do
      raw, hdrs = delivery
      expect(Didit::Webhooks.verify(raw, hdrs, SECRET, now: NOW).verified_by).to eq("X-Signature")
      expect(parse.verified_by).to be_nil
      expect(parse.body_authenticated?).to be(false)
    end

    describe Didit::Webhooks::ClientMethods do
      let(:resource) { Class.new { include Didit::Webhooks::ClientMethods }.new }
      let(:signed) { delivery }

      it "verifies through the client resource" do
        raw, hdrs = signed
        expect(resource.verify(raw, hdrs, SECRET, now: NOW).verified_by).to eq("X-Signature")
        expect(resource.verify_parsed(JSON.parse(raw), hdrs, SECRET, now: NOW).verified_by).to eq("X-Signature-V2")
        expect(resource.verify(raw, hdrs.slice("X-Signature-Simple"), SECRET, now: NOW, allow_simple: true).verified_by)
          .to eq("X-Signature-Simple")
      end

      it "passes every option on" do
        allow(Didit::Webhooks).to receive_messages(verify: :event, verify_parsed: :parsed_event)
        expect(resource.verify("b", { "h" => "v" }, [SECRET], tolerance: 5, allow_simple: true, now: 1)).to eq(:event)
        expect(resource.verify_parsed({}, {}, SECRET, tolerance: 6, now: 2)).to eq(:parsed_event)
        expect(Didit::Webhooks).to have_received(:verify)
          .with("b", { "h" => "v" }, [SECRET], tolerance: 5, allow_simple: true, now: 1)
        expect(Didit::Webhooks).to have_received(:verify_parsed).with({}, {}, SECRET, tolerance: 6, now: 2)
      end

      it "is mixed into client.webhooks, which needs no API key" do
        webhooks = Didit::Client.new.webhooks
        raw, hdrs = signed
        expect(webhooks).to be_a(described_class)
        expect(webhooks.verify(raw, hdrs, SECRET, now: NOW).verified_by).to eq("X-Signature")
      end

      it "defaults like Didit::Webhooks.verify" do
        allow(Didit::Webhooks).to receive(:verify)
        resource.verify("b", {}, SECRET)
        expect(Didit::Webhooks).to have_received(:verify)
          .with("b", {}, SECRET, tolerance: 300, allow_simple: false, now: nil)
      end
    end
  end
end
