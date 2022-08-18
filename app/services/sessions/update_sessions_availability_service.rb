module Sessions
  class UpdateSessionsAvailabilityService < ApplicationService
    # if we need to deal with offset
    attr_accessor :program

    # background job
    def initialize(program_id)
      self.program = Program.find(program_id)
      super()
    end

    def call
      program
        .sessions_with_future_end_date
        .each(
          &method(:update_session_availability)
        )
    end

    protected

    def update_session_availability(session)
      UpdateSeatsAvailabilityService.call(
        session
      )
    end
  end
end
