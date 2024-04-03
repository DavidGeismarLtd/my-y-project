module ThreeSixtyLearning
  class UpsertResourceJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(resource_name, lms_resource_class, lms_resource, account_id)
      account = Account.find(account_id)
      lms_resource_obj = lms_resource_class.constantize.new(JSON.parse(lms_resource))
      ThreeSixtyLearning::UpsertResourceService.call(resource_name, lms_resource_obj, account)
    end
  end
end
