module Triage
  class StaticAiClient < Client
    def classify(subject:, body:)
      {
        classification: "general",
        priority: "medium",
        route: "general_support",
        explanation: "Local demo static AI client response.",
        confidence: 0.6,
        signals: ["ai.demo.static_response"]
      }
    end
  end
end
