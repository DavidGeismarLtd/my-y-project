module Subscriptions
  class HandleCancelationJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(subscription_id, cancelation_event_id)
      Subscriptions::HandleCancelationService.call(
        subscription: Subscription.find(subscription_id),
        cancelation_event: StripeEvent.find(cancelation_event_id)
      )
    end
  end
end
