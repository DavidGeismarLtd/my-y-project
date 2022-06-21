module Sessions
  class RetrieveAvailableSessionsForProgram < ApplicationService
    # if we need to deal with offset
    # background job
    #
    def initialize(program_id:, limit: 5, offset: 0)
      @program_id = program_id
      @limit = limit
    end

    def call
      future_sessions.map do |session|
        session_from_lms = session.get_from_lms
        if session_from_lms.hasUserLimit.blank? || session_from_lms.userLimit.blank?
          session.update(full: false)
          session.available_seats_count = nil
        end
        learners_for_session = session.learners_from_lms
        if session_from_lms.userLimit.present?
          session.update(full:
            learners_for_session.count >= session_from_lms.userLimit)
          unless session.full
            session.available_seats_count = session_from_lms.userLimit.to_i - learners_for_session.count
          end
        end
        session unless session.full
      end.compact
    end

    private

    # def future_session_full
    #   @future_sessions ||= program.sessions_with_future_end_date.where(full: false).first(@limit)
    # end

    def future_sessions
      # pass offset and limit
      # .all
      @future_sessions ||= program.sessions_with_future_end_date.first(10)
    end

    def program
      @program ||= Program.find(@program_id)
    end
  end
end
