require "rails_helper"

RSpec.describe Triage::OpenAiClient do
  describe "#classify" do
    it "raises a clear error when API key is missing" do
      client = described_class.new(api_key: nil, requester: double(:requester))

      expect { client.classify(subject: "Subject", body: "Body") }
        .to raise_error(Triage::OpenAiClient::MissingApiKeyError, "OPENAI_API_KEY is not set")
    end

    it "returns structured hash from stubbed OpenAI response" do
      requester = double(:requester)
      allow(requester).to receive(:post).and_return(
        {
          choices: [
            {
              message: {
                content: {
                  classification: "incident",
                  priority: "high",
                  route: "technical_support",
                  explanation: "Likely outage symptoms.",
                  confidence: 0.91,
                  signals: ["ai.incident.demo"]
                }.to_json
              }
            }
          ]
        }.to_json
      )

      client = described_class.new(api_key: "test-key", requester: requester)

      result = client.classify(subject: "Outage", body: "Users cannot login")

      expect(result).to eq(
        classification: "incident",
        priority: "high",
        route: "technical_support",
        explanation: "Likely outage symptoms.",
        confidence: 0.91,
        signals: ["ai.incident.demo"]
      )
    end
  end
end
