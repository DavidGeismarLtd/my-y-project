module LearningManagementSystems
  module ThreeSixtyLearning
    module DataMappings
      class PathService < ApplicationService
        attr_accessor :lms_path

        def initialize(learning_item:)
          self.lms_path = learning_item.lms_data
          super()
        end

        def call
          {
            yunoo_title: lms_path['name'],
            description: lms_path['description'],
            author_id: Author.find_by(email: lms_path['authorId'])&.lms_id,
            skill_ids: lms_path['skillIds'].map { |skill| Skill.find_by(lms_id: skill._id)&.id },
            available_language_ids: lms_path['translationsLangs'].map { |lang| Language.find_by(code: lang['code']) }
          }
        end
      end
    end
  end
end
