# frozen_string_literal: true
require 'maglev/translate_page'
require 'maglev/fetch_site'
require 'maglev/html_chunker'

module Maglev
  class TranslatePageService < ::Maglev::TranslatePage
    MAX_CHARS_PER_CHUNK = 10_000
    OPENAI_TIMEOUT_SECS = 120
    OPENAI_MAX_RETRIES  = 2
    SLEEP_BETWEEN_RETRIES = 1.0

    def translate_text(text)
      return '' if text.blank?

      # Plain text? Just translate in one go.
      unless text.include?('<')
        return translate_with_retries(text)
      end
      Rails.logger.info("Translating text: #{text}")
      chunks = HtmlChunker.new(max_chars: MAX_CHARS_PER_CHUNK).chunk(text)
      Rails.logger.info("Chunks: #{chunks}")
      translated = chunks.map { |chunk| translate_with_retries(chunk) }
      translated.join
    rescue StandardError => e
      Rails.logger.error("[Maglev::TranslatePageService] translate_text failed: #{e.message}")
      ''
    end

    protected

    def translate_with_retries(text)
      attempts = 0
      begin
        attempts += 1
        Rails.logger.info("Translating chunk: #{text}")
        translate_with_openai(text)
      rescue StandardError => e
        raise if attempts > OPENAI_MAX_RETRIES
        Rails.logger.warn("[Maglev::TranslatePageService] retrying after error: #{e.message}")
        sleep SLEEP_BETWEEN_RETRIES
        retry
      end
    end

    def translate_with_openai(text)
      response = openai_client.chat(
        parameters: {
          model: 'gpt-4o-mini',
          messages: [
            { role: 'system', content: 'You are a helpful translator.' },
            { role: 'user', content: translation_prompt(locale, text) }
          ]
        }
      )
      extract_translation(response)
    rescue StandardError => e
      Rails.logger.error("[Maglev::TranslatePageService] Translation failed: #{e.message}")
      ''
    end

    def extract_translation(response)
      response.dig('choices', 0, 'message', 'content').to_s.strip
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
        access_token: ENV.fetch('OPENAI_API_KEY', nil),
        request_timeout: OPENAI_TIMEOUT_SECS
      )
    end

    # (Your other existing methods unchanged)
  end
end
