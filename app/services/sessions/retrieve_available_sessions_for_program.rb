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
      future_sessions.each_with_object([]) do |session, results|
        Session::UpdateSeatsAvailabilityService.call(session)
        results << session unless session.full
      end
      results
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
