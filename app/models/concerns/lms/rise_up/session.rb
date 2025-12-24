# frozen_string_literal: true

module Lms
  module RiseUp
    # import/sync methods for programs
    module Session
      extend ActiveSupport::Concern
      def retrieve_from_lms
        account
          .lms_client
          .get_session(lms_id)
      end

      def fully_booked_on_lms?
        session_from_lms = retrieve_from_lms
        return false unless session_from_lms.seats

        learners_from_lms.count >= session_from_lms.seats
      end

      def available_seats_on_lms?
        !fully_booked_on_lms?
      end


      def learners_from_lms
        account
          .lms_client
          .retrieve_classroom_session_registrations_by_session_id(lms_id)
      end

      class_methods do
        def upsert_from_rise_up(lms_session, account)
          training = ::RiseUp::Training.find_by(
            lms_id: lms_session.idtraining.to_s,
            account_id: account.id
          )
          if training
            upsert(
              {
                start_date: lms_session.startdate,
                end_date: lms_session.enddate,
                lms_id: lms_session.id,
                lms_data: lms_session,
                lms_name: "#{training.lms_name} - #{lms_session.startdate} - #{lms_session.enddate} - #{lms_session.location} - room #{lms_session.room}",
                rise_up_training_id: training.id,
                account_id: account.id
              },
              unique_by: %i[lms_id account_id]
            )
          else
            Sentry.capture_message(
              "RU Training #{lms_session.idtraining} not found for session #{lms_session.id}",
              extra: { lms_session: }
            )
          end
        end
      end
    end
  end
end
