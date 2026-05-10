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
        response_format: { type: "json_object" },
        messages: [
          {
            role: "system",
            content: <<~TEXT.squish
              You classify support tickets. Reply with a single JSON object (keys in English) containing exactly:
              "classification" (one of: incident, billing, general),
              "priority" (one of: high, medium, low),
              "route" (technical_support, billing_support, or general_support),
              "explanation" (short string),
              "confidence" (number from 0.0 to 1.0),
              "signals" (array of short string tags).
              Output valid JSON only.
            TEXT
          },
          { role: "user", content: "Subject: #{subject}\nBody: #{body}" }
        ]
      }.to_json
    end

    def parse_structured_content(response_body)
      parsed = JSON.parse(response_body)
      content = parsed.dig("choices", 0, "message", "content")
      raise InvalidResponseError, "OpenAI response missing message content" if content.to_s.strip.empty?

      normalized = normalize_message_content(content)
      JSON.parse(normalized, symbolize_names: true)
    rescue JSON::ParserError => e
      raise InvalidResponseError, "OpenAI response was not valid JSON: #{e.message}"
    end

    def normalize_message_content(content)
      text = content.to_s.strip
      text = text.sub(/\A```(?:json)?\s*/i, "").sub(/\s*```\z/, "")
      text.strip
    end

    class DefaultRequester
      def post(uri:, headers:, body:)
        request = Net::HTTP::Post.new(uri)
        headers.each { |key, value| request[key] = value }
        request.body = body

        response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") do |http|
          http.request(request)
        end

        unless response.is_a?(Net::HTTPSuccess)
          snippet = response.body.to_s.byteslice(0, 800)
          raise InvalidResponseError, "OpenAI HTTP #{response.code}: #{snippet}"
        end

        response.body
      end
    end
  end
end
