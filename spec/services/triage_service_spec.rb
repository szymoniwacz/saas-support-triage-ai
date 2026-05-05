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
    end

    it "prioritizes incident when both billing and incident signals exist" do
      ticket = Ticket.new(subject: "Billing issue during outage", body: "Invoice question while app is down")

      result = described_class.call(ticket)

      expect(result).to have_attributes(
        classification: "incident",
        priority: "high",
        route: "technical_support"
      )
    end

    it "does not classify download text as incident" do
      ticket = Ticket.new(subject: "Download report", body: "I cannot download the monthly CSV report")

      result = described_class.call(ticket)

      expect(result.classification).not_to eq("incident")
    end
  end
end
