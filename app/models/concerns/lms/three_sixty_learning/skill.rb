# frozen_string_literal: true

module Lms
  module ThreeSixtyLearning
    # import/sync methods for skills
    module Skill
      extend ActiveSupport::Concern

      def retrieve_from_lms
        account
          .lms_client
          .get_skill(_id)
      end

      class_methods do
        def upsert_from_360(lms_skill, account)
          base_attributes = {
            lms_data: lms_skill,
            lms_id: lms_skill._id,
            lms_name: lms_skill.name,
            account_id: account.id,
            identifier: lms_skill.name.parameterize,
            lms_source: 'three_sixty_learning'
          }
          existing_skill = find_by(lms_id: lms_skill._id, account_id: account.id)
          if existing_skill
            existing_skill.update(base_attributes)
          else
            create(base_attributes.merge(import_translatable_attributes(lms_skill, account)))
          end
        end

        # we initialize each language with what's sent from LMS
        def import_translatable_attributes(lms_skill, account)
          account.available_languages_codes.each_with_object({}) do |language_code, hash|
            hash["yunoo_name_#{language_code}"] = lms_skill.name
          end
        end
      end
    end
  end
end
