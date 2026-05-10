require "rails_helper"

RSpec.describe "POST /triage", type: :request do
  it "returns triage result as JSON" do
    expect do
      post "/triage",
           params: {
             subject: "Production outage",
             body: "Users cannot login and see 500 errors"
           },
           as: :json
    end.to change(Ticket, :count).by(1)

    expect(response).to have_http_status(:ok)
    json = response.parsed_body
    expect(json["classification"]).to eq("incident")
    expect(json["priority"]).to eq("high")
    expect(json["route"]).to eq("technical_support")
    expect(json).to include("explanation", "confidence", "signals")

    ticket = Ticket.order(:id).last
    expect(ticket.subject).to eq("Production outage")
    expect(ticket.body).to eq("Users cannot login and see 500 errors")
    expect(ticket.classification).to eq(json["classification"])
    expect(ticket.priority).to eq(json["priority"])
    expect(ticket.route).to eq(json["route"])
    expect(ticket.explanation).to eq(json["explanation"])
    expect(ticket.confidence).to eq(json["confidence"])
    expect(ticket.signals).to eq(json["signals"])
  end

  it "returns 422 when subject is missing" do
    expect do
      post "/triage", params: { body: "Only body" }, as: :json
    end.not_to change(Ticket, :count)

    expect(response).to have_http_status(:unprocessable_content)
    json = response.parsed_body
    expect(json["errors"]).to be_a(Hash)
    expect(json["errors"]["subject"]).to be_present
  end

  it "returns 422 when body is missing" do
    expect do
      post "/triage", params: { subject: "Only subject" }, as: :json
    end.not_to change(Ticket, :count)

    expect(response).to have_http_status(:unprocessable_content)
    json = response.parsed_body
    expect(json["errors"]).to be_a(Hash)
    expect(json["errors"]["body"]).to be_present
  end

  it "accepts JSON POST without CSRF when forgery protection is enabled" do
    previous = Rails.application.config.action_controller.allow_forgery_protection
    Rails.application.config.action_controller.allow_forgery_protection = true
    begin
      expect do
        post "/triage",
             params: {
               subject: "Production outage",
               body: "Users cannot login"
             },
             as: :json
      end.to change(Ticket, :count).by(1)

      expect(response).to have_http_status(:ok)
    ensure
      Rails.application.config.action_controller.allow_forgery_protection = previous
    end
  end

  it "supports engine=deterministic" do
    post "/triage",
         params: {
           subject: "Production outage",
           body: "Users cannot login and see 500 errors",
           engine: "deterministic"
         },
         as: :json

    expect(response).to have_http_status(:ok)
    json = response.parsed_body
    expect(json["classification"]).to eq("incident")
    expect(json["priority"]).to eq("high")
    expect(json["route"]).to eq("technical_support")
    expect(json).to include("explanation", "confidence", "signals")
  end

  it "supports engine=ai_static with local static AI client" do
    post "/triage",
         params: {
           subject: "Production outage",
           body: "Users cannot login and see 500 errors",
           engine: "ai_static"
         },
         as: :json

    expect(response).to have_http_status(:ok)
    json = response.parsed_body
    expect(json["classification"]).to eq("general")
    expect(json["priority"]).to eq("medium")
    expect(json["route"]).to eq("general_support")
    expect(json["explanation"]).to eq("Local demo static AI client response.")
    expect(json["confidence"]).to eq(0.6)
    expect(json["signals"]).to eq(["ai.demo.static_response"])
  end

  it "falls back to static client for engine=ai when OPENAI_API_KEY is unset" do
    original = ENV["OPENAI_API_KEY"]
    ENV.delete("OPENAI_API_KEY")
    begin
      post "/triage",
           params: {
             subject: "Production outage",
             body: "Users cannot login and see 500 errors",
             engine: "ai"
           },
           as: :json

      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json["explanation"]).to eq("Local demo static AI client response.")
    ensure
      ENV["OPENAI_API_KEY"] = original
    end
  end

  it "uses OpenAI-backed client for engine=ai when OPENAI_API_KEY is set" do
    fake_client = instance_double(Triage::OpenAiClient)
    allow(fake_client).to receive(:classify).and_return(
      classification: "incident",
      priority: "high",
      route: "technical_support",
      explanation: "Stubbed OpenAI triage.",
      confidence: 0.91,
      signals: ["stub.openai"]
    )
    allow(Triage::OpenAiClient).to receive(:new).and_return(fake_client)

    original = ENV["OPENAI_API_KEY"]
    ENV["OPENAI_API_KEY"] = "test-key-openai-wired"
    begin
      post "/triage",
           params: {
             subject: "Production outage",
             body: "Users cannot login and see 500 errors",
             engine: "ai"
           },
           as: :json

      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json["classification"]).to eq("incident")
      expect(json["route"]).to eq("technical_support")
      expect(json["signals"]).to eq(["stub.openai"])
    ensure
      ENV["OPENAI_API_KEY"] = original
    end
  end

  it "returns 400 for unknown engine" do
    expect do
      post "/triage",
           params: {
             subject: "Production outage",
             body: "Users cannot login and see 500 errors",
             engine: "unknown"
           },
           as: :json
    end.not_to change(Ticket, :count)

    expect(response).to have_http_status(:bad_request)
    json = response.parsed_body
    expect(json["errors"]).to be_a(Hash)
    expect(json["errors"]["engine"]).to be_present
  end
end
