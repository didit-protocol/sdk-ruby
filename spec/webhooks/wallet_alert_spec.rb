# frozen_string_literal: true

require_relative "webhooks_helper"

module WebhookSpecs
  RSpec.describe "Didit::Webhooks wallet.alert.triggered" do
    include WebhookSpecs

    let(:fields) do
      {
        alert_id: "aaaaaaaa-0000-4000-8000-000000000001",
        alert_event: "opened",
        alert_status: "OPEN",
        alert_code: "SANCTIONS_EXPOSURE",
        alert_title: "Sanctions exposure",
        risk_score: 92,
        severity: "CRITICAL",
        sanctions_hit: true,
        triggered_at: "2026-12-03T09:00:00.123456+00:00",
        screened_address_id: "bbbbbbbb-0000-4000-8000-000000000001",
        wallet_address: "0x1111111111111111111111111111111111111111",
        blockchain: "BASE",
        dominant_risk_category: "sanctions",
        ongoing_monitoring: true,
        screening_source: "TRANSACTION",
        transaction_id: "cccccccc-0000-4000-8000-000000000001"
      }
    end

    def receive_alert(**changes)
      body, headers = delivery(payload(webhook_type: "wallet.alert.triggered", **changes))
      Didit::Webhooks.verify(body, headers, SECRET, now: NOW)
    end

    it "reads every field of a signed delivery" do
      event = receive_alert(**fields)
      expect(event).to be_an_instance_of(Didit::Webhooks::WalletAlertTriggeredEvent).and(be_body_authenticated)
      expect(event).to have_attributes(**fields, triggered_at: Time.iso8601(fields[:triggered_at]))
    end

    it "keeps null fields and values this version does not know" do
      changes = { alert_event: "some_future_event", alert_status: "SOME_FUTURE_STATUS",
                  alert_code: "SOME_FUTURE_CODE", severity: "SOME_FUTURE_SEVERITY",
                  screening_source: "SOME_FUTURE_SOURCE", triggered_at: nil,
                  dominant_risk_category: nil, transaction_id: nil }
      expect(receive_alert(**fields, **changes)).to have_attributes(**changes)
    end
  end
end
