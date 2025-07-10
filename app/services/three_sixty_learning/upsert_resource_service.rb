module ThreeSixtyLearning
  class UpsertResourceService < ApplicationService
    attr_accessor :resource_name, :lms_resource, :account

    def initialize(resource_name, lms_resource, account)
      self.resource_name = resource_name
      self.lms_resource = lms_resource
      self.account = account
    end

    def call
      ActiveRecord::Base.transaction do
        resource_name
          .classify
          .constantize
          .upsert_from_360(
            lms_resource,
            account
          )
      end
    end
  end
end
