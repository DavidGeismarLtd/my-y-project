module Sessions
  class UpdateSessionsAvailabilityJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(program_id)
      Sessions::UpdateSessionsAvailabilityService.call(
        program_id
      )
    end
  end
end
