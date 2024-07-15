require 'net/http'
require 'uri'
require 'json'

class OpenaiService
  OPENAI_API_KEY = ENV.fetch('OPENAI_API_KEY', nil)
  OPENAI_API_URL = 'https://api.openai.com/v1/engines/davinci-codex/completions'

  def self.generate_code(prompt)
    uri = URI.parse(OPENAI_API_URL)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true

    request = Net::HTTP::Post.new(uri.request_uri)
    request['Content-Type'] = 'application/json'
    request['Authorization'] = "Bearer #{OPENAI_API_KEY}"
    request.body = {
      prompt:,
      max_tokens: 1000
    }.to_json

    chat = client.chat(
      parameters: {
        model: 'gpt-4',
        messages: [{ role: 'user', content: prompt_with_constraints }],
        temperature: 0.9
      }
    )

    response = http.request(request)

    JSON.parse(response.body)['choices'].first['text']
  rescue StandardError => e
    Rails.logger.error("OpenAI API error: #{e.message}")
    nil
  end
end
