module Seed
  class OpenaiContentGenerationService < ApplicationService
    attr_accessor :prompt, :max_character

    def initialize(prompt:, max_character: 219)
      self.prompt = prompt
      self.max_character = max_character
    end

    # problem 1 : sometimes even though we specify the language in which to generate the text
    # it will still generate text in the language in which the question was asked
    # solution -> localizing the prompts for better results ?
    def call
      chat = client.chat(
        parameters: {
          model: 'gpt-3.5-turbo', # Required.
          messages: [{ role: 'user', content: prompt }], # Required.
          temperature: 0.9
        }
      )
      result = chat&.dig('choices')&.first&.dig('message', 'content')
      # split the first max_character characters
      # and return the first part
      if result
        result[0..max_character].gsub(/\A"|"\Z/, '')
      else
        FFaker::Lorem.characters(max_character)
      end
    end

    private

    def prompt_with_constraints
      "#{prompt} Max : #{max_character} characters"
    end

    def client
      @client ||= OpenAI::Client.new(access_token: ENV.fetch('OPENAI_API_KEY', ''))
    end
  end
end
