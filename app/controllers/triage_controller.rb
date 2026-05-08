class TriageController < ApplicationController
  # JSON API-style clients (e.g. curl) do not send a session CSRF token.
  skip_forgery_protection only: :create

  def create
    ticket = Ticket.new(ticket_params)

    unless ticket.valid?
      render json: { errors: ticket.errors.messages }, status: :unprocessable_entity
      return
    end

    result = nil
    Ticket.transaction do
      ticket.save!
      result = TriageService.call(ticket, engine: params[:engine])
      ticket.update!(
        classification: result.classification,
        priority: result.priority,
        route: result.route,
        explanation: result.explanation,
        confidence: result.confidence,
        signals: result.signals
      )
    end

    render json: result.to_h
  rescue TriageService::UnknownEngineError => e
    render json: { errors: { engine: [e.message] } }, status: :bad_request
  end

  private

  def ticket_params
    params.permit(:subject, :body)
  end
end
