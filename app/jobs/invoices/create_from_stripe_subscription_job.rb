module Invoices
  class CreateFromStripeSubscriptionJob < ApplicationJob
    sidekiq_options queue: 'invoices', retry: 3  # Set maximum retries to 3

    # Custom retry delay logic
    sidekiq_retry_in do |count|
      # Exponential backoff, for example
      10 * (count + 1)  # Delay in seconds
    end

    def perform(stripe_invoice_id, stripe_subscription_id, stripe_event_id, livemode)
      ActsAsTenant.without_tenant do
        subscription = Subscription.find_by(stripe_id: stripe_subscription_id)
        raise "Subscription not found for stripe_subscription_id: #{stripe_subscription_id}" unless subscription

        stripe_event = StripeEvent.find(stripe_event_id)
        stripe_event.update(subscription_id: subscription.id)
        Invoices::UpsertFromStripeService.call(
          stripe_invoice_id:,
          originator: subscription,
          livemode:
        )
      end
    end
  end
end
