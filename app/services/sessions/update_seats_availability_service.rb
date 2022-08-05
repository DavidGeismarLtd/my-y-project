# this module updates available seats on the session
module Sessions
  class UpdateSeatsAvailabilityService < ApplicationService
    attr_accessor :session

    def initialize(session)
      self.session = session
      super()
    end

    def call
      update_from_lms_session
      update_from_lms_learners
    rescue Learning360::ApiResponseError => e
      if e.message == 'programSession_not_found'
        session.destroy
      else
        raise e
      end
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
      return unless lms_session.userLimit.present?

      session.update(
        fully_booked: lms_learners.count >= lms_session.userLimit,
        available_seats_count: lms_session.userLimit.to_i - lms_learners.count
      )
    end

    # FIXME: Should be move on the lms_session object
    def limitless_lms_session?
      lms_session.hasUserLimit.blank? || lms_session.userLimit.blank?
    end
  end
end
