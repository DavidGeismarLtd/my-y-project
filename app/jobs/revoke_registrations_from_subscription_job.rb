class RevokeRegistrationsFromSubscriptionJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(subscription_id)
    subscription = Subscription.find(subscription_id)
    subscription.registrations.map(&:revoke_access!)
  end
end
