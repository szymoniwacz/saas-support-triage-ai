class TriageService
  DEFAULT_ENGINE = Triage::DeterministicEngine.new

  def self.call(ticket)
    new(ticket).call
  end

  def initialize(ticket)
    @ticket = ticket
  end

  def call
    DEFAULT_ENGINE.call(ticket)
  end

  private

  attr_reader :ticket
end
