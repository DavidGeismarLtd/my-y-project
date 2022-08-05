# frozen_string_literal: true

module Lms
  # import/sync methods for skills
  module Skill
    extend ActiveSupport::Concern
    class_methods do
      def tenant(account_id)
        return Account.find(account_id) if account_id

        ActsAsTenant.current_tenant
      end

      def import_from_360(account_id = nil)
        ActsAsTenant.current_tenant = tenant(account_id) if account_id

        ActsAsTenant
          .current_tenant
          .lms_client
          .retrieve_skills
      end

      def create_or_update_from_360(lms_skill)
        find_by_lms_id_and_upsert(
          lms_skill._id,
          lms_data: lms_skill
        )
      end

      def find_by_lms_id_and_upsert(lms_id, attributes = {})
        skill = find_by_lms_id(lms_id)
        unless skill
          # we only update yunoo_name on create
          return create(
            attributes.merge(
              yunoo_name: attributes[:lms_data].name
            )
          )
        end

        skill.skip_yunoo_name_validation = true
        skill.update!(attributes)
        skill
      end

      def find_by_lms_id(lms_skill_id)
        where(
          'lms_data @> ?',
          { _id: lms_skill_id }.to_json
        ).first
      end
    end
  end
end
