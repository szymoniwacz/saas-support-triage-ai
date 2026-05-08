class TriageService
  class UnknownEngineError < StandardError; end

  DEFAULT_ENGINE_NAME = "deterministic"

  def self.call(ticket, engine: nil)
    new(ticket, engine: engine).call
  end

  def initialize(ticket, engine: nil)
    @ticket = ticket
    @engine_name = (engine.presence || DEFAULT_ENGINE_NAME).to_s
  end

  def call
    engine.call(ticket)
  end

  private

  attr_reader :ticket, :engine_name

  def engine
    case engine_name
    when "deterministic"
      Triage::DeterministicEngine.new
    when "ai"
      Triage::AiEngine.new(client: Triage::StaticAiClient.new)
    else
      raise UnknownEngineError, "Unknown engine: #{engine_name}"
    end
  end
end
