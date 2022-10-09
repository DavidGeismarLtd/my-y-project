module Sessions
  class UpdateSessionsAvailabilityJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(product_id)
      Sessions::UpdateSessionsAvailabilityService.call(
        product_id
      )
    end
  end
end
