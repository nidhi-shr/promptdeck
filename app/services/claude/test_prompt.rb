require "net/http"
require "json"

module Claude
  # Calls the Anthropic Messages API with a prompt body and returns the result.
  # Uses Net::HTTP (stdlib) to keep the dependency surface small.
  class TestPrompt
    Result = Struct.new(:success?, :response_text, :error_message,
      :duration_ms, keyword_init: true)

    API_URL = "https://api.anthropic.com/v1/messages"
    API_VERSION = "2023-06-01"
    DEFAULT_MODEL = "claude-sonnet-4-6"
    MAX_TOKENS = 1024
    READ_TIMEOUT = 60

    def initialize(prompt:, model: DEFAULT_MODEL, api_key: ENV["ANTHROPIC_API_KEY"])
      @prompt = prompt
      @model = model
      @api_key = api_key
    end

    def call
      return missing_key_result if @api_key.to_s.strip.empty?

      started = Time.current
      response = post_to_anthropic
      duration_ms = ((Time.current - started) * 1000).to_i

      if response.is_a?(Net::HTTPSuccess)
        text = JSON.parse(response.body).dig("content", 0, "text")
        Result.new(success?: true, response_text: text, duration_ms: duration_ms)
      else
        Result.new(success?: false,
          error_message: extract_error(response),
          duration_ms: duration_ms)
      end
    rescue => e
      Result.new(success?: false,
        error_message: "Request failed: #{e.class}: #{e.message}",
        duration_ms: 0)
    end

    private

    def post_to_anthropic
      uri = URI(API_URL)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = true
      http.read_timeout = READ_TIMEOUT
      request = Net::HTTP::Post.new(uri.request_uri, headers)
      request.body = body.to_json
      http.request(request)
    end

    def headers
      {
        "x-api-key" => @api_key,
        "anthropic-version" => API_VERSION,
        "content-type" => "application/json"
      }
    end

    def body
      {
        model: @model,
        max_tokens: MAX_TOKENS,
        messages: [{role: "user", content: @prompt.body}]
      }
    end

    def extract_error(response)
      parsed = JSON.parse(response.body) rescue nil
      parsed&.dig("error", "message") ||
        "Anthropic API returned HTTP #{response.code}"
    end

    def missing_key_result
      Result.new(
        success?: false,
        error_message: "ANTHROPIC_API_KEY not set — add it to .env to enable live testing.",
        duration_ms: 0
      )
    end
  end
end
