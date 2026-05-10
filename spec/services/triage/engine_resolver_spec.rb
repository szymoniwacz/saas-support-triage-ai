require "rails_helper"

RSpec.describe Triage::EngineResolver do
  describe "#resolve" do
    it "returns deterministic engine by default" do
      resolver = described_class.new(engine_name: nil)

      expect(resolver.resolve).to be_a(Triage::DeterministicEngine)
    end

    it "returns deterministic engine for deterministic selector" do
      resolver = described_class.new(engine_name: "deterministic")

      expect(resolver.resolve).to be_a(Triage::DeterministicEngine)
    end

    it "returns ai engine with static client for ai selector" do
      resolver = described_class.new(engine_name: "ai")
      engine = resolver.resolve

      expect(engine).to be_a(Triage::AiEngine)
      result = engine.call(Ticket.new(subject: "Any subject", body: "Any body"))
      expect(result.explanation).to eq("Local demo static AI client response.")
      expect(result.signals).to eq(["ai.demo.static_response"])
    end

    it "raises for unknown engine" do
      resolver = described_class.new(engine_name: "unknown")

      expect { resolver.resolve }
        .to raise_error(Triage::EngineResolver::UnknownEngineError, "Unknown engine: unknown")
    end
  end
end
