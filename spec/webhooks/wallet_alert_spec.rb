# frozen_string_literal: true

require_relative "webhooks_helper"

module WebhookSpecs
  RSpec.describe "the wallet.alert.triggered event" do
    include WebhookSpecs

    let(:body) do
      {
        "alert_id" => "aaaaaaaa-0000-4000-8000-000000000001",
        "alert_event" => "opened",
        "alert_status" => "OPEN",
        "alert_code" => "SANCTIONS_EXPOSURE",
        "alert_title" => "Sanctions exposure",
        "risk_score" => 92,
        "severity" => "CRITICAL",
        "sanctions_hit" => true,
        "triggered_at" => "2026-12-03T09:00:00.123456+00:00",
        "screened_address_id" => "bbbbbbbb-0000-4000-8000-000000000001",
        "wallet_address" => "0x1111111111111111111111111111111111111111",
        "blockchain" => "BASE",
        "dominant_risk_category" => "sanctions",
        "ongoing_monitoring" => true,
        "screening_source" => "TRANSACTION",
        "transaction_id" => "cccccccc-0000-4000-8000-000000000001",
        "event_id" => "dddddddd-0000-4000-8000-000000000001",
        "application_id" => "eeeeeeee-0000-4000-8000-000000000001",
        "environment" => "live",
        "timestamp" => NOW,
        "created_at" => NOW,
        "webhook_type" => "wallet.alert.triggered"
      }
    end

    def receive_delivery(data, only: nil)
      raw, headers = delivery(data)
      headers = headers.slice(only, "X-Timestamp") if only
      Didit::Webhooks.verify(raw, headers, SECRET, now: NOW)
    end

    it "reads every field of a signed delivery" do
      event = receive_delivery(body)
      expect(event).to be_an_instance_of(Didit::Webhooks::WalletAlertTriggeredEvent)
      expect(event).to have_attributes(verified_by: "X-Signature", body_authenticated?: true)
      typed = body.merge("triggered_at" => Time.iso8601("2026-12-03T09:00:00.123456Z"))
      expect(event).to have_attributes(**typed.transform_keys(&:to_sym))
      expect(event.deconstruct_keys(nil)).to eq(typed.transform_keys(&:to_sym))
      expect(event.to_h).to eq(body.transform_keys(&:to_sym))
    end

    it "verifies with only the canonical signature" do
      event = receive_delivery(body, only: "X-Signature-V2")
      expect(event).to be_an_instance_of(Didit::Webhooks::WalletAlertTriggeredEvent)
      expect(event).to have_attributes(verified_by: "X-Signature-V2", risk_score: 92)
    end

    it "keeps null fields and values this version does not know" do
      changed = {
        alert_event: "some_future_event", alert_status: "SOME_FUTURE_STATUS", alert_code: "SOME_FUTURE_CODE",
        severity: "SOME_FUTURE_SEVERITY", screening_source: "SOME_FUTURE_SOURCE",
        triggered_at: nil, dominant_risk_category: nil, transaction_id: nil
      }
      event = receive_delivery(body.merge(changed.transform_keys(&:to_s), "some_future_field" => 1))
      expect(event).to be_an_instance_of(Didit::Webhooks::WalletAlertTriggeredEvent)
      expect(event).to have_attributes(**changed)
      expect(event[:some_future_field]).to eq(1)
    end

    it "never raises on malformed fields and keeps them as sent" do
      changed = { alert_id: ["x"], risk_score: "high", sanctions_hit: "yes", triggered_at: "yesterday" }
      event = receive_delivery(body.except("blockchain").merge(changed.transform_keys(&:to_s)))
      expect(event).to be_an_instance_of(Didit::Webhooks::WalletAlertTriggeredEvent)
      expect(event).to have_attributes(**changed, blockchain: nil, wallet_address: body["wallet_address"])
    end

    it "keeps a similar unknown type as an UnknownEvent" do
      data = body.merge("webhook_type" => "wallet.alert.cleared")
      event = receive_delivery(data)
      expect(event).to be_an_instance_of(Didit::Webhooks::UnknownEvent)
      expect(event.to_h).to eq(data.transform_keys(&:to_sym))
    end

    it "rejects a tampered body" do
      raw, headers = delivery(body)
      tampered = raw.sub('"risk_score":92', '"risk_score":1')
      expect(tampered).not_to eq(raw)
      expect { Didit::Webhooks.verify(tampered, headers, SECRET, now: NOW) }
        .to raise_error(verification_error(:invalid_signature))
    end

    it "rejects a signed body that is not a JSON object" do
      raw = '{"webhook_type":"wallet.alert.triggered"'
      headers = { "X-Signature" => sign(SECRET, raw), "X-Timestamp" => NOW.to_s }
      expect { Didit::Webhooks.verify(raw, headers, SECRET, now: NOW) }
        .to raise_error(verification_error(:invalid_payload))
    end
  end
end
