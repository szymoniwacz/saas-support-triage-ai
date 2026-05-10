require "rails_helper"
require "yaml"

RSpec.describe "Triage evaluation dataset" do
  cases = YAML.load_file(Rails.root.join("spec/fixtures/triage_cases.yml"))

  def score_engine(cases, engine:)
    classification_matches = 0
    priority_matches = 0

    cases.each do |tc|
      ticket = Ticket.new(subject: tc.fetch("subject"), body: tc.fetch("body"))
      expected_classification = tc.fetch("classification")
      expected_priority = tc.fetch("priority")

      result = TriageService.call(ticket, engine: engine)

      classification_matches += 1 if result.classification == expected_classification
      priority_matches += 1 if result.priority == expected_priority
    end

    [classification_matches, priority_matches]
  end

  it "reports deterministic, static baseline, and optional OpenAI scores" do
    total = cases.size

    det_cls, det_pri = score_engine(cases, engine: "deterministic")
    static_cls, static_pri = score_engine(cases, engine: "ai_static")

    puts "Evaluation summary (#{total} cases):"
    puts "  deterministic: classification #{det_cls}/#{total}, priority #{det_pri}/#{total}"
    puts "  ai(static):    classification #{static_cls}/#{total}, priority #{static_pri}/#{total}"

    expect(det_cls).to eq(total)
    expect(det_pri).to eq(total)
    expect(static_cls).to be_between(0, total)
    expect(static_pri).to be_between(0, total)

    api_key = ENV.fetch("OPENAI_API_KEY", "").to_s.strip
    if api_key.present?
      live_cls, live_pri = score_engine(cases, engine: "ai")
      puts "  ai(openai):    classification #{live_cls}/#{total}, priority #{live_pri}/#{total}"
      expect(live_cls).to be_between(0, total)
      expect(live_pri).to be_between(0, total)
    else
      puts "  ai(openai):    skipped (set OPENAI_API_KEY to score live gpt-4o-mini vs fixtures)"
    end
  end
end
