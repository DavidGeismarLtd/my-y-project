module LearningManagementSystems
  module RiseUp
    module DataMappings
      class TrainingService < ApplicationService
        attr_accessor :lms_training

        def initialize(learning_item:)
          self.lms_training = learning_item.lms_data
          super()
        end

        # TODO: who is the author of the training?
        # idUser Id user of the creator of the training.
        # or creators 	Id user of the creators.
        def call
          {
            yunoo_title:,
            description:,
            skill_ids:,
            language_id:,
            category_ids:,
            duration_in_minutes:,
            goals:
          }
        end

        private

        def yunoo_title
          lms_training['title']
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

        def goals
          Nokogiri::HTML(lms_training['objective']).text
        end

        def description
          Nokogiri::HTML(lms_training['description']).text
        end

        def skill_ids
          lms_training['skills']&.map { |lms_skill_id| Skill.find_by(lms_id: lms_skill_id)&.id }&.compact
        end
      end
    end
  end
end
