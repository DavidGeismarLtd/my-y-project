# frozen_string_literal: true

module Lms
  module ThreeSixtyLearning
    # import/sync methods for programs
    module Session
      extend ActiveSupport::Concern

      def lms_access_url
        tenant_lms_base_url = ActsAsTenant.current_tenant.global_config.three_sixty_learning_base_url
        lms_base_url = 'https://app.360learning.com/'
        lms_base_url = tenant_lms_base_url if tenant_lms_base_url.present?

        "#{lms_base_url}session/#{_id}/home"
      end

      def retrieve_from_lms
        account
          .lms_client
          .get_session(_id)
      end

      def learners_from_lms
        account
          .lms_client
          .retrieve_program_session_users(_id)
      end

      def fully_booked_on_lms?
        session_from_lms = retrieve_from_lms
        return false unless session_from_lms.hasUserLimit

        return false unless session_from_lms.userLimit

        learners_from_lms.count >= session_from_lms.userLimit
      end

      def available_seats_on_lms?
        !fully_booked_on_lms?
      end

      class_methods do
        def upsert_from_360(lms_session, account)
          program = ::ThreeSixtyLearning::Program.find_by(
            lms_id: lms_session.programTemplate,
            account_id: account.id
          )
          if program
            upsert(
              {
                start_date: lms_session.startDate,
                end_date: lms_session.endDate,
                lms_name: lms_session.name,
                lms_id: lms_session._id,
                lms_data: lms_session,
                program_id: program.id,
                account_id: account.id
              },
              unique_by: %i[lms_id account_id]
            )
          else
            Sentry.capture_message(
              "No corresponding program found for session #{lms_session._id}",
              level: 'warning'
            )
          end
        end
      end
    end
  end
end
