module Invoices
  class CreateFromStripePaymentIntentJob < ApplicationJob
    sidekiq_options queue: 'invoices', retry: 3  # Set maximum retries to 3

    # Custom retry delay logic
    sidekiq_retry_in do |count|
      # Exponential backoff, for example
      10 * (count + 1)  # Delay in seconds
    end

    def perform(stripe_invoice_id, stripe_payment_intent_id, livemode)
      ActsAsTenant.without_tenant do
        payment_transaction = PaymentTransaction.find_by("stripe_payment_intent->>'id' = ?", stripe_payment_intent_id)

        unless payment_transaction
          raise "PaymentTransaction not found for stripe_payment_intent_id: #{stripe_payment_intent_id}"
        end

        Invoices::UpsertFromStripeService.call(
          stripe_invoice_id:,
          originator: payment_transaction,
          livemode:
        )
      end
    end
  end
end
