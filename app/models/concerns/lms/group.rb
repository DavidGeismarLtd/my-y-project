# frozen_string_literal: true

module Lms
  # import/sync methods for groups
  module Group
    class ExceededProcessableRemoteGroupsLimit < StandardError; end
    PROCESSABLE_REMOTE_GROUPS_LIMIT = 300
    extend ActiveSupport::Concern
    include Resource
    def lms_access_url
      tenant_lms_base_url = ActsAsTenant.current_tenant.global_config.lms_base_url
      lms_base_url = 'https://app.360learning.com/'
      lms_base_url = tenant_lms_base_url if tenant_lms_base_url.present?

      "#{lms_base_url}group/#{_id}/home"
    end

    class_methods do
      def import_from_360(account_id = nil)
        return @remote_groups if @remote_groups.present?

        ActsAsTenant.current_tenant = tenant(account_id) if account_id

        @remote_groups = ActsAsTenant
                         .current_tenant
                         .lms_client
                         .retrieve_groups
        if @remote_groups.count > PROCESSABLE_REMOTE_GROUPS_LIMIT
          raise ExceededProcessableRemoteGroupsLimit, "#{@remote_groups.count} groups received"
        end

        @remote_groups
      end

      def create_or_update_from_360(lms_group)
        find_by_lms_id_and_upsert(
          lms_group._id,
          lms_data: lms_group
        )
      end

      def find_by_lms_id_and_upsert(lms_id, attributes = {})
        group = find_by_lms_id(lms_id)
        return create!(attributes) unless group

        group.update!(attributes)
        group
      end
    end
  end
end
