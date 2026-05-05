class TriageResult
  attr_reader :classification, :priority, :route, :explanation, :confidence, :signals

  def initialize(classification:, priority:, route:, explanation:, confidence:, signals:)
    @classification = classification
    @priority = priority
    @route = route
    @explanation = explanation
    @confidence = confidence
    @signals = signals.freeze
    freeze
  end

  def to_h
    {
      classification: classification,
      priority: priority,
      route: route,
      explanation: explanation,
      confidence: confidence,
      signals: signals
    }
  end
end
