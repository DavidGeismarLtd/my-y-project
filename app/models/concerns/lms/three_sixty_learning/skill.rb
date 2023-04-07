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
            account_id:,
            yunoo_name: lms_skill.name,
            lms_source: 'three_sixty_learning'
          )
        end
      end
    end
  end
end
