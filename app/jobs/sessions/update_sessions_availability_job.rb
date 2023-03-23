module Sessions
  class UpdateSessionsAvailabilityJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(product_id, account_id)
      account = Account.find(account_id)
      case account.lms_type
      when 'three_sixty_learning'
        LearningManagementSystems::ThreeSixtyLearning::UpdateSessionsAvailabilityService.call(
          product_id
        )
        # when 'rise_up'
        #   LearningManagementSystems::RiseUp::UpdateSessionsAvailabilityService.call(
        #     product_id
        #   )
      end
    end
  end
end
