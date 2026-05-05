require "rails_helper"

RSpec.describe Ticket, type: :model do
  it "is valid with subject and body" do
    ticket = Ticket.new(subject: "Help", body: "Details here")

    expect(ticket).to be_valid
  end

  it "requires subject" do
    ticket = Ticket.new(subject: "", body: "Details")

    expect(ticket).not_to be_valid
    expect(ticket.errors[:subject]).to be_present
  end

  it "requires body" do
    ticket = Ticket.new(subject: "Help", body: "")

    expect(ticket).not_to be_valid
    expect(ticket.errors[:body]).to be_present
  end
end
