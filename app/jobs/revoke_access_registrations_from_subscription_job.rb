class RevokeAccessRegistrationsFromSubscriptionJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(subscription_id, cancelation_event_id)
    cancelation_event = StripeEvent.find(cancelation_event_id)
    subscription = Subscription.find(subscription_id)
    ActiveRecord::Base.transaction do
      subscription.registrations.map do |registration|
        registration.revoke_access!(stripe_event:)
      end
      subscription.organization_credits.update_all(
        status: 'canceled',
        cancelation_event_id: cancelation_event.id,
        canceled_at: Time.at(cancelation_event.data['data']['object']['canceled_at'])
      )
    end
  end
end
