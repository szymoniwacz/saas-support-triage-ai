require "rails_helper"

RSpec.describe Triage::AiEngine do
  describe "#call" do
    it "implements the Triage::Engine interface and returns TriageResult" do
      fake_client = Class.new do
        def classify(subject:, body:)
          {
            classification: "incident",
            priority: "high",
            route: "technical_support",
            explanation: "AI model indicates production-impacting outage symptoms.",
            confidence: 0.87,
            signals: ["ai.incident.outage", "ai.incident.login_failure"]
          }
        end
      end.new

      engine = described_class.new(client: fake_client)
      ticket = Ticket.new(subject: "Production outage", body: "Users cannot login")

      result = engine.call(ticket)

      expect(result).to be_a(TriageResult)
      expect(result).to have_attributes(
        classification: "incident",
        priority: "high",
        route: "technical_support",
        explanation: "AI model indicates production-impacting outage symptoms.",
        confidence: 0.87,
        signals: ["ai.incident.outage", "ai.incident.login_failure"]
      )
    end

    it "passes ticket subject and body to the client" do
      observed_args = nil

      fake_client = Class.new do
        define_method(:classify) do |subject:, body:|
          observed_args = { subject: subject, body: body }
          {
            classification: "general",
            priority: "low",
            route: "general_support",
            explanation: "No urgent indicators detected.",
            confidence: 0.3,
            signals: []
          }
        end

        define_method(:observed_args) { observed_args }
      end.new

      engine = described_class.new(client: fake_client)
      ticket = Ticket.new(subject: "Question", body: "How can I rename a workspace?")

      engine.call(ticket)

      expect(fake_client.observed_args).to eq(
        subject: "Question",
        body: "How can I rename a workspace?"
      )
    end
  end
end
