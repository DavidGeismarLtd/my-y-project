# this module updates available seats on the session
module LearningManagementSystems
  module RiseUp
    class UpdateSeatsAvailabilityService < ApplicationService
      include RiseUpApiRescue
      attr_accessor :session, :account

      def initialize(session)
        self.session = session
        self.account = session.account
        super()
      end

      def call
        handle_rise_up_expired_token(account) do
          update_from_lms_session
          update_from_lms_learners
        end
      rescue ::RiseUp::ApiResponseError => e
        raise e unless e.message.include?('not_found')

        session.destroy
      end

      protected

      def lms_session
        @lms_session ||= session.retrieve_from_lms
      end

      def lms_learners
        @lms_learners ||= session.learners_from_lms
      end

      def update_from_lms_session
        return unless limitless_lms_session?

        session.update!(
          fully_booked: false,
          available_seats_count: nil
        )
      end

      def update_from_lms_learners
        return unless lms_session.seats

        session.update(
          fully_booked: lms_learners.count >= lms_session.seats,
          available_seats_count: lms_session.seats.to_i - lms_learners.count
        )
      end

      # FIXME: Should be move on the lms_session object
      def limitless_lms_session?
        lms_session.seats.blank?
      end
    end
  end
end
