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

# No secret, no route: never serve an alert endpoint that cannot verify what it receives.
if ENV.fetch("DIDIT_ALERT_SECRET", "").empty?
  raise ArgumentError, "Set DIDIT_ALERT_SECRET to the Alert webhook destination's secret (whsec_...)."
end

# Verifies each alert and answers 204, or 400 with the reason. Didit treats 401, 403, 404
# and 410 as a destination to reconnect, so a failed check answers 400.
class DiditAlertApp
  TEXT = { "content-type" => "text/plain" }.freeze
  # Alerts are a few kilobytes; anything larger is refused before it is read in full.
  MAX_BODY = 64 * 1024
  # How many handled alert_ids this process remembers to skip retries.
  MAX_SEEN = 10_000

  def initialize(secret)
    @secret = secret
    # alert_id => true, oldest first. One process only: with several workers or hosts, claim
    # each alert_id with a unique insert in your database instead.
    @seen = {}
    @pending = {}
    @changed = ConditionVariable.new
    @lock = Mutex.new
  end

  def call(env)
    return [405, TEXT.merge("allow" => "POST"), ["Method Not Allowed"]] unless env["REQUEST_METHOD"] == "POST"

    # The raw body, exactly as received and bounded, and the Rack env for the headers.
    body = read_body(env)
    return [413, TEXT, ["Payload Too Large"]] if body.nil?

    alert = Didit::Webhooks.verify_alert(body, env, @secret)
    once(alert.alert_id) { handle(alert, env["rack.errors"]) }
    [204, {}, []]
  rescue Didit::WebhookVerificationError => e
    [400, TEXT, [e.reason.to_s]]
  end

  private

  # At most MAX_BODY bytes; nil when the body is larger.
  def read_body(env)
    return if env["CONTENT_LENGTH"].to_i > MAX_BODY

    body = env["rack.input"]&.read(MAX_BODY + 1).to_s
    body.bytesize > MAX_BODY ? nil : body
  end

  # Retries carry the same alert_id: run the block once per alert, also when a retry arrives
  # on another thread while the first delivery is still being handled. An alert whose
  # handling raised is not marked, so Didit's retry handles it again. An alert without a
  # text alert_id cannot be told apart from another one, so it is always handled.
  def once(alert_id)
    return yield unless alert_id.is_a?(String) && !alert_id.empty?

    @lock.synchronize do
      loop do
        return if @seen.key?(alert_id)
        break unless @pending.key?(alert_id) || @pending.size >= MAX_SEEN

        @changed.wait(@lock)
      end
      @pending[alert_id] = true
    end

    begin
      yield
      handled = true
    ensure
      @lock.synchronize do
        if handled
          @seen[alert_id] = true
          @seen.shift while @seen.size > MAX_SEEN
        end
        @pending.delete(alert_id)
        @changed.broadcast
      end
    end
  end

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
  run DiditAlertApp.new(ENV.fetch("DIDIT_ALERT_SECRET"))
end
