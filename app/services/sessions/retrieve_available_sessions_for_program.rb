module Sessions
  class RetrieveAvailableSessionsForProgram < ApplicationService
    def initialize(program_id:, limit: 5)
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

    def future_sessions
      @future_sessions ||= program.sessions_with_future_end_date.first(@limit)
    end

    def program
      @program ||= Program.find(@program_id)
    end
  end
end
