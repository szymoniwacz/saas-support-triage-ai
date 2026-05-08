require "json"
require "net/http"
require "uri"

module Triage
  class OpenAiClient < Client
    class MissingApiKeyError < StandardError; end
    class InvalidResponseError < StandardError; end

    OPENAI_URI = URI("https://api.openai.com/v1/chat/completions")
    DEFAULT_MODEL = "gpt-4o-mini"

    def initialize(api_key: ENV["OPENAI_API_KEY"], requester: DefaultRequester.new)
      @api_key = api_key
      @requester = requester
    end

    def classify(subject:, body:)
      raise MissingApiKeyError, "OPENAI_API_KEY is not set" if api_key.to_s.strip.empty?

      response_body = requester.post(
        uri: OPENAI_URI,
        headers: request_headers,
        body: request_body(subject: subject, body: body)
      )

      parse_structured_content(response_body)
    end

    private

    attr_reader :api_key, :requester

    def request_headers
      {
        "Content-Type" => "application/json",
        "Authorization" => "Bearer #{api_key}"
      }
    end

    def request_body(subject:, body:)
      {
        model: DEFAULT_MODEL,
        temperature: 0,
        messages: [
          { role: "system", content: "Return only JSON with classification, priority, route, explanation, confidence, signals." },
          { role: "user", content: "Subject: #{subject}\nBody: #{body}" }
        ]
      }.to_json
    end

    def parse_structured_content(response_body)
      parsed = JSON.parse(response_body)
      content = parsed.dig("choices", 0, "message", "content")
      raise InvalidResponseError, "OpenAI response missing message content" if content.to_s.strip.empty?

      JSON.parse(content, symbolize_names: true)
    rescue JSON::ParserError => e
      raise InvalidResponseError, "OpenAI response was not valid JSON: #{e.message}"
    end

    class DefaultRequester
      def post(uri:, headers:, body:)
        request = Net::HTTP::Post.new(uri)
        headers.each { |key, value| request[key] = value }
        request.body = body

        response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") do |http|
          http.request(request)
        end

        response.body
      end
    end
  end
end
