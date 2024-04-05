module OpenAI
  # Custom error class for encapsulating OpenAI API errors
  class Error < StandardError
    attr_reader :message

    def initialize(message = nil)
      @message = message
      super(message)
    end
  end
end

module Seed
  class OpenaiContentGenerationService < ApplicationService
    attr_accessor :prompt, :max_character, :language, :truncate

    def initialize(prompt:, language:, max_character: 1000, truncate: true)
      self.prompt = prompt
      self.max_character = max_character
      self.language = language
      self.truncate = truncate
    end

    # problem 1 : sometimes even though we specify the language in which to generate the text
    # it will still generate text in the language in which the question was asked
    # solution -> localizing the prompts for better results ?
    def call
      # log prompt with constraints
      Rails.logger.info("Prompt with constraints: #{prompt_with_constraints}")
      chat = client.chat(
        parameters: {
          model: 'gpt-4', # Required.
          messages: [{ role: 'user', content: prompt_with_constraints }], # Required.
          temperature: 0.9
        }
      )
      # log chat
      Rails.logger.info("Chat: #{chat}")
      raise OpenAI::Error, chat['error']['message'] if chat['error']

      result = chat&.dig('choices')&.first&.dig('message', 'content')
      # split the first max_character characters
      # and return the first part
      # log prompt max_character language and result
      Rails.logger.info("Prompt: #{prompt} | Max Character: #{max_character} | Language: #{language} | Result: #{result}")
      if result
        if truncate
          result[0..max_character].gsub(/\A['"]|['"]\Z/, '')
        else
          result.gsub(/\A['"]|['"]\Z/, '')
        end
      else
        FFaker::Lorem.paragraph[0, max_character]
      end
    rescue Faraday::TimeoutError, JSON::ParserError => e
      FFaker::Lorem.paragraph[0, max_character]
    end

    private

    def prompt_with_constraints
      "#{prompt} #{language_prompt} #{max_character_prompt}"
    end

    def language_prompt
      I18n.t('prompts.openai.language', locale: language)
    end

    def max_character_prompt
      I18n.t('prompts.openai.max_character', max_character:, locale: language)
    end

    def client
      @client ||= OpenAI::Client.new(access_token: ENV.fetch('OPENAI_API_KEY', ''))
    end
  end
end
