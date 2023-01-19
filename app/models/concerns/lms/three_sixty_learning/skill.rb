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
        def create_or_update_from_360(lms_skill, account_id)
          find_by_lms_id_and_upsert(
            lms_skill._id,
            lms_data: lms_skill,
            account_id:
          )
        end

        def find_by_lms_id_and_upsert(lms_id, attributes = {})
          skill = find_by(
            lms_id:,
            account_id: attributes[:account_id]
          )
          unless skill
            # we only update yunoo_name on create
            return create(
              attributes.merge(
                lms_id:,
                yunoo_name: attributes[:lms_data].name,
                account_id: attributes[:account_id]
              )
            )
          end
          skill.skip_yunoo_name_validation = true
          skill.update!(attributes)
          skill
        end
      end
    end
  end
end
