require "rails_helper"

RSpec.describe Triage::StaticAiClient do
  describe "#classify" do
    it "returns structured response compatible with Triage::AiEngine" do
      result = described_class.new.classify(subject: "Anything", body: "Anything")

      expect(result).to include(
        :classification,
        :priority,
        :route,
        :explanation,
        :confidence,
        :signals
      )
      expect(result[:confidence]).to be_a(Numeric)
      expect(result[:confidence]).to be_between(0.0, 1.0)
      expect(result[:signals]).to be_an(Array)
    end
  end
end
