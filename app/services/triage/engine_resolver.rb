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
      when "ai_static"
        Triage::AiEngine.new(client: Triage::StaticAiClient.new)
      when "ai"
        Triage::AiEngine.new(client: ai_engine_client)
      else
        raise UnknownEngineError, "Unknown engine: #{engine_name}"
      end
    end

    private

    attr_reader :engine_name

    def ai_engine_client
      if openai_api_key.present?
        Triage::OpenAiClient.new
      else
        Triage::StaticAiClient.new
      end
    end

    def openai_api_key
      ENV.fetch("OPENAI_API_KEY", "").to_s.strip
    end
  end
end
