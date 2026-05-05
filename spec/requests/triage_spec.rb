require "rails_helper"

RSpec.describe "POST /triage", type: :request do
  it "returns triage result as JSON" do
    post "/triage",
         params: {
           subject: "Production outage",
           body: "Users cannot login and see 500 errors"
         },
         as: :json

    expect(response).to have_http_status(:ok)
    json = response.parsed_body
    expect(json["classification"]).to eq("incident")
    expect(json["priority"]).to eq("high")
    expect(json["route"]).to eq("technical_support")
    expect(json).to include("explanation", "confidence", "signals")
  end

  it "returns 422 when subject is missing" do
    post "/triage", params: { body: "Only body" }, as: :json

    expect(response).to have_http_status(:unprocessable_content)
    json = response.parsed_body
    expect(json["errors"]).to be_a(Hash)
    expect(json["errors"]["subject"]).to be_present
  end

  it "returns 422 when body is missing" do
    post "/triage", params: { subject: "Only subject" }, as: :json

    expect(response).to have_http_status(:unprocessable_content)
    json = response.parsed_body
    expect(json["errors"]).to be_a(Hash)
    expect(json["errors"]["body"]).to be_present
  end

  it "accepts JSON POST without CSRF when forgery protection is enabled" do
    previous = Rails.application.config.action_controller.allow_forgery_protection
    Rails.application.config.action_controller.allow_forgery_protection = true
    begin
      post "/triage",
           params: {
             subject: "Production outage",
             body: "Users cannot login"
           },
           as: :json

      expect(response).to have_http_status(:ok)
    ensure
      Rails.application.config.action_controller.allow_forgery_protection = previous
    end
  end
end
