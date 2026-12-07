# frozen_string_literal: true

# Didit Alert webhook receiver (team alerts, alert.*) as a plain Rack application.
#
#   gem install didit-sdk rack rackup puma
#   DIDIT_ALERT_SECRET=whsec_... rackup examples/alert_webhooks.ru
#
# Then add an Alert webhook destination in the Didit console (Organization settings >
# Team notifications) for https://<your host>/alerts/didit. Its secret is not the
# verification webhook secret.

require "didit"

# Verifies each alert and answers 204, or 400 with the reason. Didit treats 401, 403, 404
# and 410 as a destination to reconnect, so a failed check answers 400.
class DiditAlertApp
  TEXT = { "content-type" => "text/plain" }.freeze

  def initialize
    @seen = {} # alert_id => true; use your database in production
  end

  def call(env)
    return [405, TEXT, ["Method Not Allowed"]] unless env["REQUEST_METHOD"] == "POST"

    # The raw body, exactly as received, and the Rack env for the headers.
    body = env["rack.input"]&.read.to_s
    alert = Didit::Webhooks.verify_alert(body, env, ENV.fetch("DIDIT_ALERT_SECRET"))
    # Retries carry the same alert_id: handle each alert once.
    handle(alert, env["rack.errors"]) unless @seen.key?(alert.alert_id)
    @seen[alert.alert_id] = true
    [204, {}, []]
  rescue Didit::WebhookVerificationError => e
    [400, TEXT, [e.reason.to_s]]
  end

  private

  def handle(alert, log)
    case alert
    in Didit::Webhooks::ServiceDegradedAlert(data: Didit::Webhooks::ServiceStatusAlertData(service_name:, status:))
      log.puts("Didit service #{service_name} is #{status}")
    in Didit::Webhooks::BillingAutorefillFailedAlert(data:)
      log.puts("Didit auto-refill failed#{" and is paused" if data&.paused}")
    in Didit::Webhooks::UnknownAlert
      log.puts("Didit #{alert.webhook_type} alert, unknown to this SDK version")
    else
      log.puts("Didit #{alert.webhook_type} (#{alert.severity}): #{alert.title} #{alert.url}")
    end
  end
end

map "/alerts/didit" do
  run DiditAlertApp.new
end
