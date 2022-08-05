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
        return @remote_skills if @remote_skills.present?

        ActsAsTenant.current_tenant = tenant(account_id) if account_id

        @remote_skills = ActsAsTenant
                         .current_tenant
                         .lms_client
                         .retrieve_skills
        if @remote_skills.count > PROCESSABLE_REMOTE_SKILLS_LIMIT
          raise ExceededProcessableRemoteSkillsLimit, "#{@remote_skills.count} skills received"
        end

        @remote_skills
      end

      def create_or_update_from_360(lms_skill, account_id)
        find_by_lms_id_and_upsert(
          lms_skill._id,
          lms_data: lms_skill,
          account_id: account_id
        )
      end

      def find_by_lms_id_and_upsert(lms_id, attributes = {})
        skill = find_by_lms_id(lms_id)
        unless skill
          # we only update yunoo_name on create
          return create(
            attributes.merge(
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
