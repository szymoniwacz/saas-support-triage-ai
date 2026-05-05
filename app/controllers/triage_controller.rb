class TriageController < ApplicationController
  def create
    ticket = Ticket.new(ticket_params)

    if ticket.valid?
      render json: TriageService.call(ticket).to_h
    else
      render json: { errors: ticket.errors.messages }, status: :unprocessable_entity
    end
  end

  private

  def ticket_params
    params.permit(:subject, :body)
  end
end
