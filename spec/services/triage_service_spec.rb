require "rails_helper"

RSpec.describe TriageService do
  describe ".call" do
    it "returns high-priority incident triage for outage-like content" do
      ticket = Ticket.new(subject: "Production outage", body: "Users cannot login and see 500 errors")

      result = described_class.call(ticket)

      expect(result).to have_attributes(
        classification: "incident",
        priority: "high",
        route: "technical_support"
      )
      expect(result.explanation).to include("incident keywords")
      expect(result.confidence).to be_between(0.0, 1.0)
      expect(result.signals).to include("incident.outage", "incident.cannot_login", "incident.http_500")
    end

    it "returns medium-priority billing triage for billing content" do
      ticket = Ticket.new(subject: "Refund request", body: "I was charged twice on this invoice")

      result = described_class.call(ticket)

      expect(result).to have_attributes(
        classification: "billing",
        priority: "medium",
        route: "billing_support"
      )
      expect(result.explanation).to include("billing keywords")
      expect(result.confidence).to be_between(0.0, 1.0)
      expect(result.signals).to include("billing.refund", "billing.charged", "billing.invoice")
    end

    it "returns low-priority general triage when no known signals exist" do
      ticket = Ticket.new(subject: "Question", body: "How do I update my team profile?")

      result = described_class.call(ticket)

      expect(result).to have_attributes(
        classification: "general",
        priority: "low",
        route: "general_support"
      )
      expect(result.explanation).to include("No incident or billing signals")
      expect(result.confidence).to eq(0.2)
      expect(result.signals).to eq([])
    end

    it "prioritizes incident when both billing and incident signals exist" do
      ticket = Ticket.new(subject: "Billing issue during outage", body: "Invoice question while app is down")

      result = described_class.call(ticket)

      expect(result).to have_attributes(
        classification: "incident",
        priority: "high",
        route: "technical_support"
      )
      expect(result.signals).to include("incident.outage", "incident.down")
      expect(result.signals).not_to include("billing.invoice")
    end

    it "does not classify download text as incident" do
      ticket = Ticket.new(subject: "Download report", body: "I cannot download the monthly CSV report")

      result = described_class.call(ticket)

      expect(result.classification).not_to eq("incident")
      expect(result.confidence).to eq(0.2)
      expect(result.signals).to eq([])
    end

    it "increases confidence when more/stronger signals match" do
      weak_ticket = Ticket.new(subject: "Question", body: "App is down")
      strong_ticket = Ticket.new(subject: "Outage", body: "Users cannot login and see 500 error")

      weak_result = described_class.call(weak_ticket)
      strong_result = described_class.call(strong_ticket)

      expect(weak_result.classification).to eq("incident")
      expect(strong_result.classification).to eq("incident")
      expect(strong_result.confidence).to be > weak_result.confidence
    end
  end
end
