class GrantAccessRegistrationsFromSubscriptionJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(subscription_id, stripe_event_id)
    subscription = Subscription.find(subscription_id)
    stripe_event = StripeEvent.find(stripe_event_id)
    ActiveRecord::Base.transaction do
      subscription.registrations.map do |registration|
        registration.grant_access!(stripe_event:)
      end
      subscription.organization_credits.update_all(
        status: 'valid',
        canceled_at: Time.at(cancelation_event.data['data']['object']['canceled_at'])
      )
    end
  end
end
