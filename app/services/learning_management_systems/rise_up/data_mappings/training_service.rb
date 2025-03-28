module LearningManagementSystems
  module RiseUp
    module DataMappings
      class TrainingService < ApplicationService
        attr_accessor :lms_training, :learning_item, :account

        def initialize(learning_item:)
          self.lms_training  = learning_item.lms_data
          self.learning_item = learning_item
          self.account       = learning_item.account

          super()
        end

       
        def call
          translatable_data = {}

          # First add the main language data from the top level of lms_training.
          main_locale = extract_locale(lms_training["language"])
          translatable_data.merge!(build_attributes_for(main_locale, lms_training))

          # Then loop through each translation and add its attributes.
          (lms_training["translations"] || []).each do |translation|
            locale = extract_locale(translation["language"])
            translatable_data.merge!(build_attributes_for(locale, translation))
          end

          # Merge in non-translatable fields.
          translatable_data.merge!(
            skill_ids: skill_ids,
            language_id: language_id,
            category_ids: category_ids,
            duration_in_minutes: duration_in_minutes
          )
        end

        private

            # Build a hash with keys like "yunoo_title_fr", "description_fr", and "goals_fr"
        # using the provided source hash (either the top-level lms_training or a translation).
        def build_attributes_for(locale, source)
          {
            "yunoo_title_#{locale}" => source["title"],
            "description_#{locale}"   => parse_html(source["description"]),
            "goals_#{locale}"         => parse_html(source["objective"])
          }
        end

        # Extracts the base locale from a language string (e.g. "fr-FR" becomes "fr").
        def extract_locale(code)
          code.to_s.split('-').first.downcase
        end

        # Parses HTML and returns the plain text.
        def parse_html(html)
          return nil unless html.present?
          Nokogiri::HTML(html).text.strip
        end

        def duration_in_minutes
          lms_training['eduduration']
        end

        def category_ids
          lms_training['categories']&.map do |lms_category_id|
            Category.find_by(lms_id: lms_category_id)&.id
          end&.compact
        end

        def language_id
          Language.find_by(code: lms_training['language']&.split('-')&.first)&.id
        end

        def skill_ids
          lms_training['skills']&.map { |lms_skill_id| Skill.find_by(lms_id: lms_skill_id)&.id }&.compact
        end
      end
    end
  end
end
