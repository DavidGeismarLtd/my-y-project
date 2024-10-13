module Stripe
  module Subscriptions
    class CreateFromCheckoutSessionService < ApplicationService
      attr_accessor :checkout_session, :stripe_event, :account, :user

      def initialize(checkout_session:, stripe_event:, account:, user:)
        self.checkout_session = checkout_session
        self.stripe_event = stripe_event
        self.account = account
        self.user = user
        super()
      end

      def call
        stripe_event.update(subscription:)
        subscription
      end

      private

      def subscription
        @subscription ||= Subscription.create!(
          user:,
          account:,
          stripe_id: checkout_session['subscription']['id'],
          stripe_data: checkout_session['subscription'],
          current_period_start: Time.at(checkout_session['subscription']['current_period_start']),
          current_period_end: Time.at(checkout_session['subscription']['current_period_end']),
          status: checkout_session['subscription']['status'],
          start_date: Time.at(checkout_session['subscription']['start_date']),
          payment_transaction:
        )
      end
    end
  end
end
