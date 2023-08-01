module Subscriptions
  class HandleCancelationService < ApplicationService
    attr_accessor :subscription, :cancelation_event

    def initialize(subscription:, cancelation_event:)
      self.subscription = subscription
      self.cancelation_event = cancelation_event
    end

    def call
      # rethink how this should be done properly
      ActiveRecord::Base.transaction do
        subscription.registrations.each do |registration|
          registration.revoke_access!(stripe_event: cancelation_event, rationale: 'subscription_canceled')
        end
        subscription.organization_credits.update_all(
          status: 'canceled',
          cancelation_event_id: cancelation_event.id,
          canceled_at: Time.at(cancelation_event.data['data']['object']['canceled_at'])
        )
      end
    end
  end
end
