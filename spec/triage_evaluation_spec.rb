require "rails_helper"
require "yaml"

RSpec.describe "Triage evaluation dataset" do
  cases = YAML.load_file(Rails.root.join("spec/fixtures/triage_cases.yml"))

  it "reports deterministic vs ai classification/priority matches" do
    deterministic_classification_matches = 0
    deterministic_priority_matches = 0
    ai_classification_matches = 0
    ai_priority_matches = 0

    cases.each do |tc|
      ticket = Ticket.new(subject: tc.fetch("subject"), body: tc.fetch("body"))
      expected_classification = tc.fetch("classification")
      expected_priority = tc.fetch("priority")

      deterministic_result = TriageService.call(ticket, engine: "deterministic")
      ai_result = TriageService.call(ticket, engine: "ai")

      deterministic_classification_matches += 1 if deterministic_result.classification == expected_classification
      deterministic_priority_matches += 1 if deterministic_result.priority == expected_priority
      ai_classification_matches += 1 if ai_result.classification == expected_classification
      ai_priority_matches += 1 if ai_result.priority == expected_priority
    end

    total = cases.size
    puts "Evaluation summary (#{total} cases):"
    puts "  deterministic: classification #{deterministic_classification_matches}/#{total}, priority #{deterministic_priority_matches}/#{total}"
    puts "  ai(static):    classification #{ai_classification_matches}/#{total}, priority #{ai_priority_matches}/#{total}"

    expect(deterministic_classification_matches).to eq(total)
    expect(deterministic_priority_matches).to eq(total)
    expect(ai_classification_matches).to be_between(0, total)
    expect(ai_priority_matches).to be_between(0, total)
  end
end
