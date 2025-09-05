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
        text = response.dig('choices', 0, 'message', 'content').to_s.strip
        # strip code fences if any
        text = text.sub(/\A```(?:\w+)?\s*\n?/, '').sub(/\n?```\z/, '')

        # strip balanced wrapping quotes like: "…"
        text = text[1..-2] if text.start_with?('"') && text.end_with?('"')

        # normalize encoding and newlines
        text.encode!('UTF-8', invalid: :replace, undef: :replace)
        text.gsub("\r\n", "\n")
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

    def deep_replace_strings(obj)
      case obj
      when Hash
        # If it's a hash, go through every value and process it recursively
        obj.transform_values { |v| deep_replace_strings(v) }
      when Array
        # If it's an array, process every item recursively
        obj.map { |v| deep_replace_strings(v) }
      when String
        # If it's a string, do the replacement (provided by the block you pass)
        yield(obj)
      else
        # For numbers, booleans, nil, etc., just leave them as they are
        obj
      end
    end

    def replace_translated_text(text)
      return text if text.blank?

      text.gsub(/--([a-f0-9-]{36})--/) do |match|
        # Look up the translation using the placeholder's ID
        @translations[$1] || match
      end
    end

    def replace_translations_in_all_sections
      [page, site].each do |source|
        begin
          data = source.sections_translations
          data = deep_replace_strings(data) { |s| replace_translated_text(s) }
          # Let Rails serialize later; JSON escaping will be correct
          source.sections_translations = data

          # Optional safety check during rollout:
          JSON.parse(JSON.generate(data))
        rescue JSON::ParserError => e
          Rails.logger.info("-----------------------------------------------------------------------")
          # Log a safe JSON dump of the current (pre-parse) data
          Rails.logger.info("Faulty object (JSON.dump): #{JSON.generate(data) rescue '[unserializable]'}")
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
