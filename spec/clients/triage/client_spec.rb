require "rails_helper"

RSpec.describe Triage::Client do
  describe "#classify" do
    it "raises NotImplementedError for the base interface" do
      client = described_class.new

      expect { client.classify(subject: "Subject", body: "Body") }
        .to raise_error(NotImplementedError, /must implement #classify/)
    end
  end
end
