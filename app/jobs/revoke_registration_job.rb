class RevokeRegistrationJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(stripe_subscription_id)
    RevokeRegistrationService.call(stripe_subscription_id)
  end
end
