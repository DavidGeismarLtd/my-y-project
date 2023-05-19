module LearningManagementSystems
  module ThreeSixtyLearning
    module DataMappings
      class PathService < ApplicationService
        attr_accessor :lms_path

        def initialize(learning_item:)
          self.lms_path = learning_item.lms_data
          super()
        end

        # at the moment three sixty learning path cannot be sink with authors
        # TODO during sync add fetch author from lms and add column lms_id to author
        # what's the diff between sourceLang and defaultLang?
        def call
          {
            yunoo_title: lms_path['name'],
            description: lms_path['description'],
            # author_id: Author.find_by(email: lms_path['authorId'])&.lms_id,
            language_id: Language.find_by(code: lms_path['defaultLang'])&.id,
            skill_ids: lms_path['skillIds'].map { |lms_skill_id| Skill.find_by(lms_id: lms_skill_id)&.id },
            available_language_ids: lms_path['translationsLangs'].map do |lms_lang_code|
                                      Language.find_by(code: lms_lang_code)&.id
                                    end.compact
          }
        end
      end
    end
  end
end
