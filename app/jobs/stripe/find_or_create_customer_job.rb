module Stripe
  class FindOrCreateCustomerJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(global_id)
      billable = GlobalID::Locator.locate(global_id)
      %w[live test].each do |mode|
        ::Stripe::FindOrCreateCustomerService.call(billable:, stripe_mode: mode)
      end
    end
  end
end
