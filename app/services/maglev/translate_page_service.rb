require 'maglev/translate_page'

module Maglev
  class TranslatePageService < ::Maglev::TranslatePage
        # NOTE: this method is a placeholder for the actual translation logic.
    def translate_text(text)
      return nil if text.blank?

      translate_with_openai(text)
    end

    def translate_with_openai(text)
      openai_client.chat(
        parameters: {
          model: 'gpt-4o-mini', # Update the model name to the latest available
          messages: [
            {
              role: 'system',
              content: 'You are a helpful translator.'
            },
            {
              role: 'user',
              content: ::I18n.t(
                'maglev.prompts.translate_page.translate_text',
                text: text,
                language_code: locale,
                locale: source_locale
              )
            }
          ],
        }
      )
    end


    def openai_client
      @openai_client ||= OpenAI::Client.new(
        access_token: ENV.fetch('OPENAI_API_KEY', nil)
      )
    end
  end 
end