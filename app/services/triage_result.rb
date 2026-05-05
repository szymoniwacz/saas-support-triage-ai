class TriageResult
  attr_reader :classification, :priority, :route, :explanation

  def initialize(classification:, priority:, route:, explanation:)
    @classification = classification
    @priority = priority
    @route = route
    @explanation = explanation
    freeze
  end

  def to_h
    {
      classification: classification,
      priority: priority,
      route: route,
      explanation: explanation
    }
  end
end
