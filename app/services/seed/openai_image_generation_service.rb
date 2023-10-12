module Seed
  class OpenaiImageGenerationService < ApplicationService
    attr_accessor :prompt, :size

    def initialize(prompt:, size: '512x512')
      self.prompt = prompt
      self.size = size
    end

    def call
      response = client.images.generate(parameters: { prompt:, size: })
      response.dig('data', 0, 'url')
    rescue Faraday::TimeoutError, JSON::ParserError => e
      nil
    end

    private

    def client
      @client ||= OpenAI::Client.new(access_token: ENV.fetch('OPENAI_API_KEY', ''))
    end
  end
end
