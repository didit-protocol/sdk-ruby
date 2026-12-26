# frozen_string_literal: true

require "rack"
require "stringio"
require "timeout"
require_relative "webhooks_helper"

module WebhookSpecs
  # examples/alert_webhooks.ru, loaded once (it defines a class).
  def self.alert_example
    @alert_example ||= Rack::Builder.parse_file(File.expand_path("../../examples/alert_webhooks.ru", __dir__))
  end

  RSpec.describe "examples/alert_webhooks.ru" do
    include WebhookSpecs

    let(:app) { WebhookSpecs.alert_example }
    let(:errors) { StringIO.new }

    before do
      ENV["DIDIT_ALERT_SECRET"] = SECRET # spec_helper clears it after
      WebhookSpecs.alert_example # defines DiditAlertApp
    end

    def post(type, timestamp: Time.now.to_i, body: JSON.generate(ALERT_EXAMPLES.fetch(type)))
      env = { "HTTP_X_TIMESTAMP" => timestamp.to_s, "HTTP_X_SIGNATURE_V2" => sign(SECRET, "#{timestamp}.#{body}") }
      Rack::MockRequest.new(app).post("/alerts/didit", input: body, "rack.errors" => errors, **env)
    end

    it "answers 204 to a signed alert, dispatches on its class and handles a retry once" do
      expect(post("alert.service.degraded").status).to eq(204)
      expect(post("alert.billing.autorefill_failed").status).to eq(204)
      expect(post("alert.billing.autorefill_failed").status).to eq(204)
      expect(post("alert.test").status).to eq(204)
      unknown = ALERT_EXAMPLES.fetch("alert.test").merge("webhook_type" => "alert.new", "alert_id" => "x")
      expect(post("alert.test", body: JSON.generate(unknown)).status).to eq(204)
      console = "https://business.didit.me/console/00000000-0000-4000-8000-000000000001"
      expect(errors.string.lines).to eq(
        [
          "Didit service AML screening is degraded\n",
          "Didit auto-refill failed and is paused\n",
          "Didit alert.test (info): Test alert from Didit #{console}/settings/notifications\n",
          "Didit alert.new alert, unknown to this SDK version\n"
        ]
      )
    end

    it "answers 400 with the reason, never 401, to a stale or forged alert" do
      expect(post("alert.test", timestamp: Time.now.to_i - 301))
        .to have_attributes(status: 400, body: "timestamp_out_of_tolerance")
      body = JSON.generate(ALERT_EXAMPLES.fetch("alert.test"))
      now = Time.now.to_i
      env = { "HTTP_X_TIMESTAMP" => now.to_s, "HTTP_X_SIGNATURE_V2" => sign(SECRET, "#{now}.#{body}") }
      forged = Rack::MockRequest.new(app).post("/alerts/didit", input: body.sub("info", "critical"), **env)
      expect(forged).to have_attributes(status: 400, body: "invalid_signature")
    end

    it "answers 405 with Allow: POST to any other method" do
      response = Rack::MockRequest.new(app).get("/alerts/didit")
      expect(response).to have_attributes(status: 405)
      expect(response.headers["allow"]).to eq("POST")
    end

    it "answers 413 to a body over the limit, declared or not, without verifying it" do
      big = "x" * (DiditAlertApp::MAX_BODY + 1)
      expect(Rack::MockRequest.new(app).post("/alerts/didit", input: big).status).to eq(413)
      env = { "CONTENT_LENGTH" => (DiditAlertApp::MAX_BODY + 1).to_s }
      expect(Rack::MockRequest.new(app).post("/alerts/didit", input: "{}", **env).status).to eq(413)
      undeclared = Rack::MockRequest.env_for("/alerts/didit", method: "POST", input: big)
      undeclared.delete("CONTENT_LENGTH")
      expect(app.call(undeclared).first).to eq(413)
    end

    it "handles a retry once when it arrives while the first delivery is still being handled" do
      receiver = DiditAlertApp.new(SECRET)
      calls = Queue.new
      gate = Queue.new
      receiver.define_singleton_method(:handle) do |alert, _log|
        calls << alert.alert_id
        gate.pop
      end
      body = JSON.generate(ALERT_EXAMPLES.fetch("alert.test"))
      deliver = lambda do
        now = Time.now.to_i
        env = { "HTTP_X_TIMESTAMP" => now.to_s, "HTTP_X_SIGNATURE_V2" => sign(SECRET, "#{now}.#{body}") }
        Rack::MockRequest.new(receiver).post("/", input: body, **env).status
      end
      first = Thread.new { deliver.call }
      calls.pop # the first delivery is inside handle
      second = Thread.new { deliver.call }
      Thread.pass until second.status == "sleep" || !second.alive?
      gate.close # releases every waiting handler, so a duplicate fails below instead of hanging
      expect([first, second].map { |thread| thread.join(5)&.value }).to eq([204, 204])
      expect(calls.size).to eq(0) # the retry never reached handle
    end

    it "handles an unrelated ID while the first handler is blocked" do
      receiver = DiditAlertApp.new(SECRET)
      started = Queue.new
      release = Queue.new
      first = Thread.new do
        receiver.send(:once, ALERT_EXAMPLES.fetch("alert.test").fetch("alert_id")) do
          started << true
          release.pop
        end
      end
      handled = false
      Timeout.timeout(5) do
        started.pop
        receiver.send(:once, ALERT_EXAMPLES.fetch("alert.service.degraded").fetch("alert_id")) { handled = true }
      end
      expect(handled).to be(true)
    ensure
      release.close
      first.join
    end

    it "lets a retry handle an ID after its handler raises" do
      receiver = DiditAlertApp.new(SECRET)
      id = ALERT_EXAMPLES.fetch("alert.test").fetch("alert_id")
      expect { receiver.send(:once, id) { raise IOError } }.to raise_error(IOError)
      handled = 0
      Timeout.timeout(5) { 2.times { receiver.send(:once, id) { handled += 1 } } }
      expect(handled).to eq(1)
    end

    it "uses the fallback handler for a service alert with missing or null data" do
      service = ALERT_EXAMPLES.fetch("alert.service.degraded").except("alert_id", "data")
      [service, service.merge("data" => nil)].each do |payload|
        expect(post("alert.service.degraded", body: JSON.generate(payload)).status).to eq(204)
      end
      expect(errors.string.lines.size).to eq(2)
      expect(errors.string.lines).to all(start_with("Didit alert.service.degraded"))
    end

    it "handles every alert that has no text alert_id" do
      example = ALERT_EXAMPLES.fetch("alert.test")
      [example.except("alert_id"), example.merge("alert_id" => nil), example.merge("alert_id" => ""),
       example.merge("alert_id" => 7)].each do |payload|
        2.times { expect(post("alert.test", body: JSON.generate(payload)).status).to eq(204) }
      end
      expect(errors.string.lines.size).to eq(8)
    end

    it "remembers a bounded number of alert_ids" do
      receiver = DiditAlertApp.new(SECRET)
      receiver.define_singleton_method(:handle) { |*| nil }
      stub_const("DiditAlertApp::MAX_SEEN", 2)
      %w[a b c].each { |id| receiver.send(:once, id) { nil } }
      expect(receiver.instance_variable_get(:@seen).keys).to eq(%w[b c])
    end

    it "serves no route without DIDIT_ALERT_SECRET" do
      ENV.delete("DIDIT_ALERT_SECRET")
      path = File.expand_path("../../examples/alert_webhooks.ru", __dir__)
      expect { Rack::Builder.parse_file(path) }.to raise_error(ArgumentError, /DIDIT_ALERT_SECRET/)
    end
  end
end
