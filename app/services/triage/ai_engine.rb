module Triage
  class AiEngine < Engine
    class InvalidClientResponseError < StandardError; end

    REQUIRED_FIELDS = %i[
      classification
      priority
      route
      explanation
      confidence
      signals
    ].freeze

    def initialize(client:)
      @client = client
    end

    def call(ticket)
      raw_result = client.classify(
        subject: ticket.subject,
        body: ticket.body
      )
      validate_response!(raw_result)

      TriageResult.new(
        classification: raw_result.fetch(:classification),
        priority: raw_result.fetch(:priority),
        route: raw_result.fetch(:route),
        explanation: raw_result.fetch(:explanation),
        confidence: raw_result.fetch(:confidence),
        signals: raw_result.fetch(:signals)
      )
    end

    private

    attr_reader :client

    def validate_response!(raw_result)
      missing_fields = REQUIRED_FIELDS.reject { |field| raw_result.key?(field) }
      if missing_fields.any?
        raise InvalidClientResponseError, "AI client response missing required fields: #{missing_fields.join(', ')}"
      end

      confidence = raw_result[:confidence]
      unless confidence.is_a?(Numeric) && confidence.between?(0.0, 1.0)
        raise InvalidClientResponseError, "AI client response confidence must be numeric and between 0.0 and 1.0"
      end

      return if raw_result[:signals].is_a?(Array)

      raise InvalidClientResponseError, "AI client response signals must be an array"
    end
  end
end
