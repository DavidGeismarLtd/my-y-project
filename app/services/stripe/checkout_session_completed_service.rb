# updates shop revenue
# creates payment_transaction
# fulfills order
module Stripe
  class CheckoutSessionCompletedService < ApplicationService
    STRIPE_CHECKOUT_SESSION_EXPANDABLE_ITEMS = %w[
      line_items.data.price.product
      customer
      payment_intent
      line_items.data.discounts
    ].freeze
    attr_reader :checkout_session, :account, :stripe_event

    def initialize(checkout_session:, stripe_event:, account:)
      @checkout_session = checkout_session
      @stripe_event = stripe_event
      @account = account
    end

    def call
      current_shop.update_revenue(
        expanded_checkout_session.amount_total,
        expanded_checkout_session.payment_intent.application_fee_amount
      )
      OrderFulfillment.call(
        payment_transaction: payment_transaction,
        user: customer
      )
      Rails.logger.info 'CheckoutSessionCompletedService success'
    end

    private

    def current_shop
      @current_shop ||= account.shop
    end

    def payment_transaction
      @payment_transaction ||= PaymentTransaction.create!(
        account: account,
        user: customer,
        shop: account.shop,
        amount: expanded_checkout_session.amount_total,
        application_fee_amount: expanded_checkout_session.payment_intent.application_fee_amount,
        stripe_payment_intent: expanded_checkout_session.payment_intent,
        stripe_checkout_session: expanded_checkout_session,
        stripe_event: stripe_event
      )
    end

    def customer
      @customer ||= ::Customer.find(checkout_session.metadata[:user_id])
    end

    def expanded_checkout_session
      Rails.logger.info '----------------expanded_checkout_session------------------'
      Rails.logger.info "checkout_session_params : #{checkout_session_params}"
      Rails.logger.info "account_id : #{account.stripe_account['id']}"
      Rails.logger.info '-------------------------------------------------------------'
      @expanded_checkout_session ||= Stripe::Checkout::Session.retrieve(
        checkout_session_params,
        { stripe_account: account.stripe_account['id'] }
      )
    end

    def checkout_session_params
      {
        id: checkout_session.id,
        expand: STRIPE_CHECKOUT_SESSION_EXPANDABLE_ITEMS
      }
    end
  end
end
