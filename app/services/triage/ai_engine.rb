module Triage
  class AiEngine < Engine
    def initialize(client:)
      @client = client
    end

    def call(ticket)
      raw_result = client.classify(
        subject: ticket.subject,
        body: ticket.body
      )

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
  end
end
