module LearningManagementSystems
  module ThreeSixtyLearning
    module DataMappings
      class ProgramService < ApplicationService
        attr_accessor :lms_program

        def initialize(learning_item:)
          self.lms_program = learning_item.lms_data
          super()
        end

        def call
          {
            yunoo_title: lms_program['name'],
            description: Nokogiri::HTML(lms_program['description']).text,
            author_id: Author.find_by(email: lms_program['author'])&.id,
            skill_ids: lms_program['skills'].map { |skill| Skill.find_by(lms_id: skill['_id'])&.id }
          }
        end
      end
    end
  end
end
