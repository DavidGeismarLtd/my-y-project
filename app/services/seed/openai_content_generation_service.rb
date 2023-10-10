module Seed
  class OpenaiService < ApplicationService
    LANG_CONFIG = {
      fr: 'French',
      en: 'English',
      de: 'German',
      es: 'Spanish',
      it: 'Italian',
      ru: 'Russian',
      pt: 'Portuguese',
      nl: 'Dutch',
      pl: 'Polish',
      ja: 'Japanese',
      ko: 'Korean',
      tr: 'Turkish'
    }
    def initialize(prompt:, language_code:, max_character: 219)
      @prompt = prompt
      @max_character = max_character
      @language_code = language_code
    end

    # problem 1 : sometimes even though we specify the language in which to generate the text
    # it will still generate text in the language in which the question was asked
    # solution -> localizing the prompts for better results ?
    def call
      chat = client.chat(
        parameters: {
          model: 'gpt-3.5-turbo', # Required.
          messages: [{ role: 'user', content: }], # Required.
          temperature: 0.9
        }
      )
      result = chat&.dig('choices')&.first&.dig('message', 'content')
      # split the first max_character characters
      # and return the first part
      if result
        result[0..@max_character].gsub(/\A"|"\Z/, '')
      else
        FFaker::Lorem.characters(@max_character)
      end
    end

    private

    def content
      "#{localized_prompt} #{character_limit_prompt} #{@prompt}"
    end

    def localized_prompt
      language = LANG_CONFIG[@language_code.to_sym]
      "In #{language},"
    end

    def character_limit_prompt
      "and with an absolute maximum of #{@max_character} characters,"
    end

    def client
      @client ||= OpenAI::Client.new(access_token: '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')
    end
  end
end
