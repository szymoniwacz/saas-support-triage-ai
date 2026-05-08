require "rails_helper"
require "yaml"

RSpec.describe "Triage evaluation dataset" do
  cases = YAML.load_file(Rails.root.join("spec/fixtures/triage_cases.yml"))

  cases.each do |tc|
    it "case #{tc.fetch('id')}: #{tc.fetch('description')}" do
      ticket = Ticket.new(subject: tc.fetch("subject"), body: tc.fetch("body"))
      result = TriageService.call(ticket)

      expect(result.classification).to eq(tc.fetch("classification"))
      expect(result.priority).to eq(tc.fetch("priority"))
    end
  end
end
