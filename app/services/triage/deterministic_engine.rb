module Triage
  class DeterministicEngine < Engine
    INCIDENT_PATTERNS = [
      /\boutage\b/,
      /\bdown\b/,
      /\berror\b/,
      /\b500\b/,
      /\bcannot login\b/
    ].freeze

    BILLING_PATTERNS = [
      /\bbilling\b/,
      /\binvoice\b/,
      /\brefund\b/,
      /\bcharged\b/,
      /\bpayment\b/
    ].freeze

    def call(ticket)
      text = [ticket.subject, ticket.body].join(" ").downcase

      return incident_result if incident?(text)
      return billing_result if billing?(text)

      general_result
    end

    private

    def incident?(text)
      INCIDENT_PATTERNS.any? { |pattern| pattern.match?(text) }
    end

    def billing?(text)
      BILLING_PATTERNS.any? { |pattern| pattern.match?(text) }
    end

    def incident_result
      TriageResult.new(
        classification: "incident",
        priority: "high",
        route: "technical_support",
        explanation: "Detected incident keywords, so route to technical support with high priority."
      )
    end

    def billing_result
      TriageResult.new(
        classification: "billing",
        priority: "medium",
        route: "billing_support",
        explanation: "Detected billing keywords, so route to billing support with medium priority."
      )
    end

    def general_result
      TriageResult.new(
        classification: "general",
        priority: "low",
        route: "general_support",
        explanation: "No incident or billing signals detected, so route to general support."
      )
    end
  end
end
