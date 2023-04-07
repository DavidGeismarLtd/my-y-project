module Sessions
  class UpdateSessionsAvailabilityJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(product_id, account_id)
      account = Account.find(account_id)
      LmsType.namespace_for(account.lms_type)::UpdateSessionsAvailabilityService.call(product_id)
    end
  end
end
