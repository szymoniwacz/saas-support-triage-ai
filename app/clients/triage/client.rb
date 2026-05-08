module Triage
  class Client
    # Expected response format:
    # {
    #   classification: String,
    #   priority: String,
    #   route: String,
    #   explanation: String,
    #   confidence: Numeric (0.0..1.0),
    #   signals: Array
    # }
    def classify(subject:, body:)
      raise NotImplementedError, "#{self.class} must implement #classify"
    end
  end
end
