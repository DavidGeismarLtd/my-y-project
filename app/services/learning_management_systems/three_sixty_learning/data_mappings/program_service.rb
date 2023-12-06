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
            yunoo_title:,
            description:,
            author_id:,
            short_description:,
            skill_ids:
          }
        end

        private

        def yunoo_title
          lms_program['name']
        end

        def short_description
          description&.truncate(200)
        end

        def description
          Nokogiri::HTML(lms_program['description']).text
        end

        def author_id
          Author.find_by(email: lms_program['author'])&.id
        end

        def skill_ids
          lms_program['skills'].map { |lms_skill_id| Skill.find_by(lms_id: lms_skill_id)&.id }.compact
        end
      end
    end
  end
end
