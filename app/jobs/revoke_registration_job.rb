class RevokeRegistrationJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(stripe_subscription_id, stripe_event_id)
    RevokeRegistrationService.call(stripe_subscription_id, stripe_event_id)
  end
end
