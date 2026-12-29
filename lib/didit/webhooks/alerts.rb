# frozen_string_literal: true

module Didit
  module Webhooks
    # The organization an alert is about.
    class AlertOrganization < Didit::Model
      # Organization ID (a UUID).
      field :id, "id", :string
      # Organization name; may be empty.
      field :name, "name", :string
    end

    # The +data+ of every alert. Alert types add keys; unknown keys stay readable with {#[]}.
    class AlertData < Didit::Model
      # The event key, for example +"session_in_review"+.
      field :event, "event", :string
      # What the alert is about, for example +"Session"+ ...
      field :label, "label", :string
      # ... and its display value, for example +"#1042"+.
      field :value, "value", :string
    end

    # The +data+ of +alert.billing.autorefill_failed+.
    class BillingAutorefillFailedAlertData < AlertData
      # True when automatic top-ups are paused until you update the card.
      field :paused, "paused", :boolean
    end

    # The +data+ of +alert.service.degraded+ and +alert.service.recovered+.
    class ServiceStatusAlertData < AlertData
      # Service key from +GET /v3/status/+.
      field :service, "service", :string
      # +"degraded"+ or +"down"+ on +alert.service.degraded+, +"recovered"+ on +alert.service.recovered+.
      field :status, "status", :string
      # Incident ID from +GET /v3/status/+.
      field :incident_id, "incident_id", :string
      field :service_name, "service_name", :string
      # +"degraded"+ or +"down"+; a resolved incident keeps the last state it had.
      field :state, "state", :string
      # Affected scope, such as a registry; may be empty.
      field :affected, "affected", :string
      # Affected country in English; may be empty.
      field :country_name, "country_name", :string
      field :started_at, "started_at", :datetime
      # Nil while the incident is open.
      field :resolved_at, "resolved_at", :datetime
      # Whole minutes from start to recovery; nil while the incident is open.
      field :duration_minutes, "duration_minutes", :integer
      # English incident headline and description.
      field :title, "title", :string
      field :body, "body", :string
    end

    # A team alert (+alert.*+), the body of an Alert webhook delivery; {Didit::Webhooks.verify_alert}
    # returns the subclass for its +webhook_type+, or {UnknownAlert}.
    #
    # Alert webhooks are not verification webhooks: they have their own secret, signature and
    # payload. Every field Didit sent stays readable with {#[]} and {#to_h}, typed or not.
    class Alert < Didit::Model
      # +"alert."+ followed by the alert type.
      field :webhook_type, "webhook_type", :string
      # +"alt_"+ and 16 hex characters; every retry carries the same id, so use it to drop duplicates.
      field :alert_id, "alert_id", :string
      # Unix seconds when Didit created the alert; the same on retries.
      field :created_at, "created_at", :integer
      # +"info"+, +"warning"+ or +"critical"+.
      field :severity, "severity", :string
      field :organization, "organization", AlertOrganization
      # Short English headline.
      field :title, "title", :string
      # English explanation; may be empty.
      field :subtitle, "subtitle", :string
      field :data, "data", AlertData
      # Link to the related page in the Didit console.
      field :url, "url", :string

      # Builds the alert class that matches the payload's +webhook_type+.
      #
      # @api private
      def self.build(payload)
        data = payload.transform_keys(&:to_s) # a copy: the model freezes what it wraps
        type = data["webhook_type"]
        klass = type.is_a?(String) ? ALERT_CLASSES.fetch(type, UnknownAlert) : UnknownAlert
        klass.new(data)
      end
    end

    # +alert.verification.in_review+: a verification was completed and flagged for manual review.
    class VerificationInReviewAlert < Alert
      WEBHOOK_TYPE = "alert.verification.in_review"
    end

    # +alert.business_verification.in_review+: a business verification needs manual review.
    class BusinessVerificationInReviewAlert < Alert
      WEBHOOK_TYPE = "alert.business_verification.in_review"
    end

    # +alert.transaction.held+: transaction monitoring rules flagged a transaction for review.
    class TransactionHeldAlert < Alert
      WEBHOOK_TYPE = "alert.transaction.held"
    end

    # +alert.aml.monitoring_hit+: ongoing AML monitoring found a new hit.
    class AmlMonitoringHitAlert < Alert
      WEBHOOK_TYPE = "alert.aml.monitoring_hit"
    end

    # +alert.billing.low_balance+: the balance dropped below the threshold you set.
    class BillingLowBalanceAlert < Alert
      WEBHOOK_TYPE = "alert.billing.low_balance"
    end

    # +alert.billing.bank_connections_ending+: ongoing bank connections end unless the coming month is paid.
    class BillingBankConnectionsEndingAlert < Alert
      WEBHOOK_TYPE = "alert.billing.bank_connections_ending"
    end

    # +alert.billing.autorefill_failed+: an automatic top-up failed because the card was declined.
    class BillingAutorefillFailedAlert < Alert
      WEBHOOK_TYPE = "alert.billing.autorefill_failed"

      field :data, "data", BillingAutorefillFailedAlertData
    end

    # +alert.billing.backup_card_charged+: a declined automatic charge was paid with a backup card.
    class BillingBackupCardChargedAlert < Alert
      WEBHOOK_TYPE = "alert.billing.backup_card_charged"
    end

    # +alert.webhook.delivery_failing+: deliveries to one of your verification webhook endpoints fail.
    class WebhookDeliveryFailingAlert < Alert
      WEBHOOK_TYPE = "alert.webhook.delivery_failing"
    end

    # +alert.service.degraded+: a service your organization uses is degraded or down.
    class ServiceDegradedAlert < Alert
      WEBHOOK_TYPE = "alert.service.degraded"

      field :data, "data", ServiceStatusAlertData
    end

    # +alert.service.recovered+: that service is back to normal.
    class ServiceRecoveredAlert < Alert
      WEBHOOK_TYPE = "alert.service.recovered"

      field :data, "data", ServiceStatusAlertData
    end

    # +alert.test+: someone clicked Send test on the destination.
    class TestAlert < Alert
      WEBHOOK_TYPE = "alert.test"
    end

    # An alert type this version of the SDK does not know; the whole payload stays readable
    # with #[] and #to_h.
    class UnknownAlert < Alert
    end

    # The alert class of each +webhook_type+; any other type is an {UnknownAlert}.
    ALERT_CLASSES = {
      VerificationInReviewAlert::WEBHOOK_TYPE => VerificationInReviewAlert,
      BusinessVerificationInReviewAlert::WEBHOOK_TYPE => BusinessVerificationInReviewAlert,
      TransactionHeldAlert::WEBHOOK_TYPE => TransactionHeldAlert,
      AmlMonitoringHitAlert::WEBHOOK_TYPE => AmlMonitoringHitAlert,
      BillingLowBalanceAlert::WEBHOOK_TYPE => BillingLowBalanceAlert,
      BillingBankConnectionsEndingAlert::WEBHOOK_TYPE => BillingBankConnectionsEndingAlert,
      BillingAutorefillFailedAlert::WEBHOOK_TYPE => BillingAutorefillFailedAlert,
      BillingBackupCardChargedAlert::WEBHOOK_TYPE => BillingBackupCardChargedAlert,
      WebhookDeliveryFailingAlert::WEBHOOK_TYPE => WebhookDeliveryFailingAlert,
      ServiceDegradedAlert::WEBHOOK_TYPE => ServiceDegradedAlert,
      ServiceRecoveredAlert::WEBHOOK_TYPE => ServiceRecoveredAlert,
      TestAlert::WEBHOOK_TYPE => TestAlert
    }.freeze
  end
end
