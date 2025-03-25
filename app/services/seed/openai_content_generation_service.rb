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

    LOREM = "Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially unchanged. It was popularised in the 1960s with the release of Letraset sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like Aldus PageMaker including versions of Lorem Ipsum."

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
      attempt_api_call_with_retries
    rescue Faraday::TimeoutError, JSON::ParserError => e
      # to remove because ffaker takes to much space in a production environment
      LOREM[0, max_character]
    end

    private

    def attempt_api_call_with_retries(max_retries: 3)
      retries = 0
      begin
        chat = client.chat(
          parameters: {
            model: 'gpt-4o-mini',
            messages: [{ role: 'user', content: prompt_with_constraints }],
            temperature: 0.9
          }
        )
        # Implement response processing logic here...
        raise OpenAI::Error, chat['error']['message'] if chat['error']

        process_response(chat) # Process and return the response
      rescue OpenAI::Error => e
        raise e unless retries < max_retries && e.message.include?('Rate limit reached')

        retries += 1
        wait_time = extract_wait_time(e.message)
        Rails.logger.info("Rate limit reached. Retrying in #{wait_time} seconds...")
        sleep(wait_time)
        retry
      end
    end

    def extract_wait_time(error_message)
      if match = error_message.match(/Please try again in (\d+\.\d+|\d+)(ms|s)/)
        wait_time = match[1].to_f
        wait_time /= 1000.0 if match[2] == 'ms' # Convert milliseconds to seconds if necessary
        wait_time
      else
        5  # Default to 5 seconds if parsing fails
      end
    end

    def process_response(chat)
      result = chat.dig('choices', 0, 'message', 'content')
      Rails.logger.info("Prompt: #{prompt} | Max Character: #{max_character} | Language: #{language} | Result: #{result}")
      truncate_response(result)
    end

    def truncate_response(result)
      if result
        if truncate
          result[0..max_character].gsub(/\A['"]|['"]\Z/, '')
        else
          result.gsub(/\A['"]|['"]\Z/, '')
        end
      else
        LOREM[0, max_character]
      end
    end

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
