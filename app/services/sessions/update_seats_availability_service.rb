module Session
  class UpdateSeatsAvailabilityService
    def self.call(session)
      new(session).call
    end

    def initialize(session)
      self.session = session
    end

    def call
      update_from_lms_session
      update_from_lms_learners
      return if session.full

      session.available_seats_count = lms_session.userLimit.to_i - lms_learners.count
    end

    protected

    def lms_session
      @lms_session ||= session.get_from_lms
    end

    def lms_learners
      @lms_learners ||= session.learners_from_lms
    end

    def update_from_lms_session
      return unless limitless_lms_session?

      session.update(full: false)
      session.available_seats_count = nil
    end

    def update_from_lms_learners
      return unless lms_learners.userLimit.present?

      session.update(full: lms_learners.count >= lms_session.userLimit)
    end

    # FIXME: Should be move on the lms_session object
    def limitless_lms_session?
      lms_session.hasUserLimit.blank? || lms_session.userLimit.blank?
    end
  end
end
