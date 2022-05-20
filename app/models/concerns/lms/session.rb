# frozen_string_literal: true

module Lms
  # import/sync methods for programs
  module Session
    extend ActiveSupport::Concern
    include Resource

    def lms_access_url
      tenant_lms_base_url = ActsAsTenant.current_tenant.global_config.lms_base_url
      lms_base_url = 'https://app.360learning.com/'
      lms_base_url = tenant_lms_base_url if tenant_lms_base_url.present?

      "#{lms_base_url}session/#{_id}/home"
    end

    def get_from_360
      account
        .lms_client
        .get_session(_id)
    end

    class_methods do
      def import_from_360(account_id = nil)
        ActsAsTenant.current_tenant = tenant(account_id) if account_id

        ActsAsTenant
          .current_tenant
          .lms_client
          .retrieve_sessions
      end

      def create_or_update_from_360(lms_session)
        existing_sesssion = find_by_lms_id(lms_session._id)
        if existing_sesssion
          existing_sesssion.update_attribute('lms_data', lms_session)
        else
          create_from_360(lms_session)
        end
      end

      def create_from_360(lms_session)
        create(
          lms_data: lms_session,
          program_id: ::Program.find_by_lms_id(lms_session.programTemplate)&.id
        )
      end
    end
  end
end
