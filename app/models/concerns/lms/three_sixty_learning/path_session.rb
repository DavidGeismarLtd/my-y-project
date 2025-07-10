# frozen_string_literal: true

module Lms
  module ThreeSixtyLearning
    # import/sync methods for programs
    module PathSession
      extend ActiveSupport::Concern

      def lms_access_url
        tenant_lms_base_url = ActsAsTenant.current_tenant.global_config.three_sixty_learning_base_url
        lms_base_url = 'https://app.360learning.com/'
        lms_base_url = tenant_lms_base_url if tenant_lms_base_url.present?

        "#{lms_base_url}session/#{_id}/home"
      end

      def retrieve_from_lms
        raise 'Not implemented yet'
        # account
        #   .lms_client
        #   .get_path_session(sessionId)
      end

      class_methods do
        def upsert_from_360(lms_path_session, account)
          path = ::ThreeSixtyLearning::Path.find_by(
            lms_id: lms_path_session.pathId,
            account_id: account.id
          )
          if path
            # this should fail if the path does not exist
            upsert(
              {
                start_date: lms_path_session.startDate,
                end_date: lms_path_session.respond_to?(:endDate) ? lms_path_session.endDate : nil,
                lms_id: lms_path_session.sessionId,
                lms_data: lms_path_session,
                lms_name: lms_path_session.sessionName,
                path_id: path.id,
                account_id: account.id
              },
              unique_by: %i[lms_id account_id]
            )
          else
            Sentry.capture_message(
              "No corresponding path found for session #{lms_path_session.sessionId}",
              level: 'warning'
            )
          end
        end
      end
    end
  end
end
