module Triage
  class EngineResolver
    class UnknownEngineError < StandardError; end

    DEFAULT_ENGINE_NAME = "deterministic"

    def initialize(engine_name:)
      @engine_name = (engine_name.presence || DEFAULT_ENGINE_NAME).to_s
    end

    def resolve
      case engine_name
      when "deterministic"
        Triage::DeterministicEngine.new
      when "ai"
        Triage::AiEngine.new(client: Triage::StaticAiClient.new)
      else
        raise UnknownEngineError, "Unknown engine: #{engine_name}"
      end
    end

    private

    attr_reader :engine_name
  end
end
