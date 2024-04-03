module ThreeSixtyLearning
  class UpsertResourceJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(resource_name, lms_resource, account_id)
      account = Account.find(account_id)
      ThreeSixtyLearning::UpsertResourceService.call(resource_name, lms_resource, account)
    end
  end
end
