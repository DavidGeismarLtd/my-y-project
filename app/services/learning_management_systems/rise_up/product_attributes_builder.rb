# app/services/learning_management_systems/rise_up/product_attributes_builder.rb
module LearningManagementSystems
  module RiseUp
    class ProductAttributesBuilder
      include TranslationHelper

      attr_reader :ru_object, :account

      def initialize(ru_object, account)
        @ru_object = ru_object
        @account = account
      end

      # Merges the main (default) language attributes with any available translations.
      def build
        main_attrs.merge(other_attrs)
      end

      def main_attrs
        lms_data = ru_object.lms_data
        rise_up_main_language = lms_data["language"]
        return {} unless account.has_language?(rise_up_main_language)

        account_main_language = account.default_language_code
        {
          "yunoo_title_#{account_main_language}" => lms_data["title"],
          "headline_#{account_main_language}" => parse_and_truncate(lms_data["description"], 100),
          "short_description_#{account_main_language}" => parse_and_truncate(lms_data["description"], 200),
          "description_#{account_main_language}" => parse_text(lms_data["description"]),
          "prerequisites_#{account_main_language}" => parse_text(lms_data["prerequisites"]),
          "goals_#{account_main_language}" => parse_text(lms_data["objective"]),
          "duration_in_minutes" => lms_data["eduduration"],
        }
      end

      def other_attrs
        lms_data = ru_object.lms_data
        translations = lms_data["translations"] || []
        account.available_languages_codes.each_with_object({}) do |language_code, hash|
          translation = find_translation_by_language(translations, language_code)
          next unless translation

          hash["yunoo_title_#{language_code}"] = translation["title"]
          hash["headline_#{language_code}"] = parse_and_truncate(translation["description"], 100)
          hash["short_description_#{language_code}"] = parse_and_truncate(translation["description"], 200)
          hash["description_#{language_code}"] = parse_text(translation["description"])
          hash["prerequisites_#{language_code}"] = parse_text(translation["prerequisite"])
          hash["goals_#{language_code}"] = parse_text(translation["objective"])
        end
      end
    end
  end
end
