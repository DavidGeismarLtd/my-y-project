module Stripe
  module Subscriptions
    class FindOrCreateFromPaidInvoiceService < ApplicationService
      include StripeSupport
      attr_accessor :invoice

      def initialize(invoice:)
        self.invoice = invoice
        super()
      end

      def call
        subscription = ::Subscription.find_by(stripe_id: invoice.stripe_data['subscription'])
        if subscription.nil?
          stripe_subscription = Stripe::Subscription.retrieve(
            invoice.stripe_data['subscription'],
            stripe_headers(account: invoice.account)
          )
          subscription = ::Subscription.create!(
            user: invoice.user,
            account: invoice.account,
            stripe_id: stripe_subscription.id,
            stripe_data: stripe_subscription,
            current_period_start: Time.at(stripe_subscription.current_period_start),
            current_period_end: Time.at(stripe_subscription.current_period_end),
            status: stripe_subscription.status,
            start_date: Time.at(stripe_subscription.start_date),
            quote: invoice.quote
          )
        end
        invoice.update!(originator: subscription)
        invoice
      end
    end
  end
end
