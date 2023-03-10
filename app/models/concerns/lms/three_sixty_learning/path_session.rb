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
        account
          .lms_client
          .get_path_session(sessionId)
      end

      # def learners_from_lms
      #   account
      #     .lms_client
      #     .retrieve_program_session_users(_id)
      # end

      # def fully_booked_on_lms?
      #   session_from_lms = retrieve_from_lms
      #   return false unless session_from_lms.hasUserLimit
      #
      #   return false unless session_from_lms.userLimit
      #
      #   learners_from_lms.count >= session_from_lms.userLimit
      # end

      # def available_seats_on_lms?
      #   !fully_booked_on_lms?
      # end

      class_methods do
        def create_or_update_from_360(lms_path_session, account_id)
          existing_path_session = find_by(
            lms_id: lms_path_session.sessionId,
            account_id:
          )
          if existing_path_session
            existing_path_session.lms_data = lms_path_session
            existing_path_session.lms_name = lms_path_session.sessionName
            existing_path_session.start_date = lms_path_session.startDate
            existing_path_session.end_date = lms_path_session.endDate
            existing_path_session.save(validate: false)
          else
            create_from_360(lms_path_session, account_id)
          end
        end

        def create_from_360(lms_path_session, account_id)
          create(
            start_date: lms_path_session.startDate,
            end_date: lms_path_session.respond_to?(:endDate) ? lms_path_session.endDate : nil,
            lms_id: lms_path_session.sessionId,
            lms_data: lms_path_session,
            lms_name: lms_path_session.sessionName,
            path_id: ::ThreeSixtyLearning::Path.find_by(
              lms_id: lms_path_session.pathId,
              account_id:
            )&.id,
            account_id:
          )
        end
      end
    end
  end
end
