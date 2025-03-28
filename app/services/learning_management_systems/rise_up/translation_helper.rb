# app/services/learning_management_systems/rise_up/translation_helper.rb
module LearningManagementSystems
  module RiseUp
    module TranslationHelper
      # Finds a translation by an exact language code or by fallback (e.g. "fr" matches "fr-FR")
      def find_translation_by_language(translations, language_code)
        translations.find { |t| t["language"] == language_code } ||
          translations.find { |t| t["language"].start_with?("#{language_code}-") }
      end

      # Extracts text from HTML and strips extra whitespace.
      def parse_text(html)
        return nil unless html.present?
        Nokogiri::HTML(html).text.strip
      end

      # Extracts text from HTML and truncates it to the given length.
      def parse_and_truncate(html, length)
        text = parse_text(html)
        text.present? ? text.truncate(length) : nil
      end
    end
  end
end
