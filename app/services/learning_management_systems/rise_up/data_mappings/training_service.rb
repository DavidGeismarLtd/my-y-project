module LearningManagementSystems
  module RiseUp
    module DataMappings
      class TrainingService < ApplicationService
        attr_accessor :lms_training

        def initialize(learning_item:)
          self.lms_training = learning_item.lms_data
          super()
        end

        def call
          {
            yunoo_title: lms_training['title'],
            description: Nokogiri::HTML(lms_training['description']).text,
            author_id: Author.find_by(email: lms_training['author'])&.id,
            skill_ids: lms_training['skills'].map { |skill| Skill.find_by(lms_id: skill['_id'])&.id },
            language: lms_training['language'],
            category_ids: lms_training['categories'].map do |category_id|
                            Category.find_by(lms_id: category_id)&.id
                          end.compact,
            duration_in_minutes: lms_training['eduration']
          }
        end
      end
    end
  end
end
