require 'maglev/translate_page'
require 'maglev/fetch_site'

module Maglev
  class TranslatePageService < ::Maglev::TranslatePage
    # Public method to translate text
    def translate_text(text)
      return '' if text.blank?

      translate_with_openai(text)
    end

    protected
    
    def translate_with_openai(text)
        response = openai_client.chat(
          parameters: {
            model: 'gpt-4o-mini', # Use the latest available OpenAI model
            messages: [
              {
                role: 'system',
                content: 'You are a helpful translator.'
              },
              {
                role: 'user',
                content: translation_prompt(locale, text)
              }
            ]
          }
        )
      extract_translation(response)
    rescue StandardError => e
      Rails.logger.error("[Maglev::TranslatePageService] Translation failed: #{e.message}")
      ''
    end

    def extract_translation(response)
      # Navigate safely through the response structure
      translation = response.dig('choices', 0, 'message', 'content').to_s.strip

      ERB::Util.html_escape_once(translation)
    end

    def translation_prompt(target_locale, text)
      <<~PROMPT
        You are a professional translator.
        Translate the following text into **#{target_locale}**.

        ## Rules
        1. **Preserve all HTML structure** exactly as in the input.
           - Do not remove, modify, or translate HTML tags or attributes.
           - Only translate the **visible text content** inside the tags.
        2. If the text **does not** contain HTML tags, translate it normally.
        3. **Do not explain** your translation or add extra text.
           - Return only the translated text.
        4. If the input contains **only special characters** or is an **empty string**, return it exactly as received.
        5. Keep punctuation, whitespace, and line breaks intact.
        6. Return **plain text only**. No code fences, no surrounding quotes, no explanations.
        ## Examples
        **Input:** `<p>This is a paragraph</p>`
        **Output:** `<p>C'est un paragraphe</p>`

        **Input:** `This is a paragraph`
        **Output:** `C'est un paragraphe`

        ## Text to translate
        #{text}
      PROMPT
    end

    def openai_client
      @openai_client ||= OpenAI::Client.new(
        access_token: ENV.fetch('OPENAI_API_KEY', nil)
      )
    end



    def replace_translations_in_all_sections
      [page, site].each do |source|
        begin
          source.sections_translations = JSON.parse(replace_translated_text(source.sections_translations.to_json))
        rescue JSON::ParserError => e
          Rails.logger.info("-----------------------------------------------------------------------")
          Rails.logger.info("Faulty text : #{replace_translated_text(source.sections_translations.to_json)}")
          Rails.logger.info("-----------------------------------------------------------------------")
          Rails.logger.error("[Maglev::TranslatePageService] Failed to parse JSON: #{e.message}")
        end
      end
    end


    def prepare_translate_section(section)
      Rails.logger.info("Preparing to translate section #{section['type']}: #{section.inspect}")
      definition = theme.sections.find(section['type'])

      Rails.logger.info("Section definition: #{definition.inspect}")

      prepare_translate_settings(section, definition)
      prepare_translate_section_blocks(section, definition)
    end
  end
end
