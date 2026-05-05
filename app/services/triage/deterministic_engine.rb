module Triage
  class DeterministicEngine < Engine
    INCIDENT_RULES = [
      { name: "incident.outage", pattern: /\boutage\b/, weight: 3.0 },
      { name: "incident.down", pattern: /\bdown\b/, weight: 2.0 },
      { name: "incident.error", pattern: /\berror\b/, weight: 2.0 },
      { name: "incident.http_500", pattern: /\b500\b/, weight: 2.5 },
      { name: "incident.cannot_login", pattern: /\bcannot login\b/, weight: 3.0 }
    ].freeze

    BILLING_RULES = [
      { name: "billing.billing", pattern: /\bbilling\b/, weight: 2.0 },
      { name: "billing.invoice", pattern: /\binvoice\b/, weight: 2.0 },
      { name: "billing.refund", pattern: /\brefund\b/, weight: 3.0 },
      { name: "billing.charged", pattern: /\bcharged\b/, weight: 3.0 },
      { name: "billing.payment", pattern: /\bpayment\b/, weight: 2.0 }
    ].freeze

    def call(ticket)
      text = [ticket.subject, ticket.body].join(" ").downcase

      incident_matches = matched_rules(INCIDENT_RULES, text)
      billing_matches = matched_rules(BILLING_RULES, text)

      return incident_result(incident_matches) if incident_matches.any?
      return billing_result(billing_matches) if billing_matches.any?

      general_result
    end

    private

    def matched_rules(rules, text)
      rules.select { |rule| rule[:pattern].match?(text) }
    end

    def confidence_for(matched_rules, all_rules, min:)
      max_score = all_rules.sum { |rule| rule[:weight] }
      score = matched_rules.sum { |rule| rule[:weight] }
      normalized = score / max_score
      (min + normalized * (1.0 - min)).round(2)
    end

    def incident_result(matches)
      TriageResult.new(
        classification: "incident",
        priority: "high",
        route: "technical_support",
        explanation: "Detected incident keywords, so route to technical support with high priority.",
        confidence: confidence_for(matches, INCIDENT_RULES, min: 0.55),
        signals: matches.map { |rule| rule[:name] }
      )
    end

    def billing_result(matches)
      TriageResult.new(
        classification: "billing",
        priority: "medium",
        route: "billing_support",
        explanation: "Detected billing keywords, so route to billing support with medium priority.",
        confidence: confidence_for(matches, BILLING_RULES, min: 0.5),
        signals: matches.map { |rule| rule[:name] }
      )
    end

    def general_result
      TriageResult.new(
        classification: "general",
        priority: "low",
        route: "general_support",
        explanation: "No incident or billing signals detected, so route to general support.",
        confidence: 0.2,
        signals: []
      )
    end
  end
end
