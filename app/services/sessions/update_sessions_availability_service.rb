module Sessions
  class UpdateSessionsAvailabilityService < ApplicationService
    # if we need to deal with offset
    # background job
    def initialize(program_id)
      @program_id = program_id
    end

    def call
      program.sessions_with_future_end_date.each do |session|
        UpdateSeatsAvailabilityService.call(
          session
        )
        # update_session_availability_details!(session)
      end
    end

    # private
    #
    # def update_session_availability_details!(session)
    #   session_from_lms = session.get_from_lms
    #   if session_from_lms.hasUserLimit.blank? || session_from_lms.userLimit.blank?
    #     session.assign_attributes(
    #       available_seats_count: nil,
    #       full: false
    #     )
    #   end
    #   if session_from_lms.userLimit.present?
    #     learners_for_session = session.learners_from_lms
    #     session.full = learners_for_session.count >= session_from_lms.userLimit
    #     session.available_seats_count = session_from_lms.userLimit.to_i - learners_for_session.count unless session.full
    #   end
    #   session.save
    # end
    #
    # def program
    #   @program ||= Program.find(@program_id)
    # end
  end
end
