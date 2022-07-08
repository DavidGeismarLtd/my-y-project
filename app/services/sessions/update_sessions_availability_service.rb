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
      end
    end

    def program
      @program ||= Program.find(@program_id)
    end
  end
end
