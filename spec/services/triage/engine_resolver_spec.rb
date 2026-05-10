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

    it "returns ai engine with static client for ai_static selector" do
      resolver = described_class.new(engine_name: "ai_static")
      engine = resolver.resolve

      expect(engine).to be_a(Triage::AiEngine)
      result = engine.call(Ticket.new(subject: "Any subject", body: "Any body"))
      expect(result.explanation).to eq("Local demo static AI client response.")
      expect(result.signals).to eq(["ai.demo.static_response"])
    end

    it "returns ai engine with static client for ai when OPENAI_API_KEY is unset" do
      original = ENV["OPENAI_API_KEY"]
      ENV.delete("OPENAI_API_KEY")
      begin
        resolver = described_class.new(engine_name: "ai")
        engine = resolver.resolve

        expect(engine).to be_a(Triage::AiEngine)
        result = engine.call(Ticket.new(subject: "Any subject", body: "Any body"))
        expect(result.explanation).to eq("Local demo static AI client response.")
      ensure
        ENV["OPENAI_API_KEY"] = original
      end
    end

    it "returns ai engine with OpenAiClient for ai when OPENAI_API_KEY is set" do
      fake_client = instance_double(Triage::OpenAiClient)
      allow(fake_client).to receive(:classify).and_return(
        classification: "general",
        priority: "low",
        route: "general_support",
        explanation: "stub",
        confidence: 0.5,
        signals: []
      )
      allow(Triage::OpenAiClient).to receive(:new).and_return(fake_client)

      original = ENV["OPENAI_API_KEY"]
      ENV["OPENAI_API_KEY"] = "test-key"
      begin
        resolver = described_class.new(engine_name: "ai")
        engine = resolver.resolve

        expect(engine).to be_a(Triage::AiEngine)
        result = engine.call(Ticket.new(subject: "Any subject", body: "Any body"))
        expect(result.classification).to eq("general")
      ensure
        ENV["OPENAI_API_KEY"] = original
      end
    end

    it "raises for unknown engine" do
      resolver = described_class.new(engine_name: "unknown")

      expect { resolver.resolve }
        .to raise_error(Triage::EngineResolver::UnknownEngineError, "Unknown engine: unknown")
    end
  end
end
