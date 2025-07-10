module LearningManagementSystems
  module RiseUp
    class ProductAttributesBuilder
      include TranslationHelper

      def initialize(ru_object, account)
        @ru_object = ru_object
        @account   = account
        @lms_data  = ru_object.lms_data
        @translations_by_primary = Array(@lms_data["translations"])
          .each_with_object({}) do |tr, h|
            h[ primary_tag(tr["language"]) ] = tr
          end
      end

      def build
        # build lang-scoped attrs for every code your account supports
        attrs = @account 
          .available_languages_codes
          .each_with_object({}) do |code, memo|
            src = source_for(code)
            next unless src
            memo.merge!(attrs_for(code, src))
          end

        # always include duration
        attrs.merge("duration_in_minutes" => @lms_data["eduduration"])
      end

      private

      # strip off region so "en-US" → "en", etc
      def primary_tag(locale)
        locale.to_s.split("-", 2).first
      end

      # pick either the RiseUp main payload or one of its translations
      def source_for(lang_code)
        if lang_code == primary_tag(@lms_data["language"])
          @lms_data
        else
          @translations_by_primary[lang_code]
        end
      end

      # build the full set of keys for one language
      def attrs_for(code, src)
        {
          "yunoo_title_#{code}"           => src["title"],
          "headline_#{code}"              => parse_and_truncate(src["description"], 100),
          "short_description_#{code}"     => parse_and_truncate(src["description"], 200),
          "description_#{code}"           => parse_text(src["description"]),
          "prerequisites_#{code}"         => parse_text(src["prerequisite"]),
          "goals_#{code}"                 => parse_text(src["objective"]),
        }
      end
    end
  end
end
