# frozen_string_literal: true

module Lms
  module RiseUp
    # import/sync methods for programs
    module Session
      extend ActiveSupport::Concern
      #
      # def lms_access_url
      #   tenant_lms_base_url = ActsAsTenant.current_tenant.global_config.three_sixty_learning_base_url
      #   lms_base_url = 'https://app.360learning.com/'
      #   lms_base_url = tenant_lms_base_url if tenant_lms_base_url.present?
      #
      #   "#{lms_base_url}session/#{_id}/home"
      # end

      # def retrieve_from_lms
      #   account
      #     .lms_client
      #     .get_session(_id)
      # end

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
      #
      # def available_seats_on_lms?
      #   !fully_booked_on_lms?
      # end
      def retrieve_from_lms
        account
          .lms_client
          .get_session(lms_id)
      end

      def learners_from_lms
        account
          .lms_client
          .retrieve_program_session_users(_id)
      end

      class_methods do
        def create_or_update_from_rise_up(lms_session, account_id)
          existing_session = find_by(
            lms_id: lms_session.id,
            account_id:
          )
          if existing_session
            existing_session.lms_data = lms_session
            existing_session.start_date = lms_session.startdate
            existing_session.end_date = lms_session.enddate
            existing_session.save(validate: false)
          else
            create_from_rise_up(lms_session, account_id)
          end
        end

        def create_from_rise_up(lms_session, account_id)
          create(
            start_date: lms_session.startdate,
            end_date: lms_session.enddate,
            lms_id: lms_session.id,
            lms_data: lms_session,
            training: ::RiseUp::Training.find_by(
              lms_id: lms_session.idtraining,
              account_id:
            ),
            account_id:
          )
        end
      end
    end
  end
end
