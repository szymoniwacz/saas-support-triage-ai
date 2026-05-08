class TriageService
  UnknownEngineError = Triage::EngineResolver::UnknownEngineError

  def self.call(ticket, engine: nil)
    new(ticket, engine: engine).call
  end

  def initialize(ticket, engine: nil)
    @ticket = ticket
    @engine_name = engine
  end

  def call
    resolver.resolve.call(ticket)
  end

  private

  attr_reader :ticket, :engine_name

  def resolver
    Triage::EngineResolver.new(engine_name: engine_name)
  end
end
