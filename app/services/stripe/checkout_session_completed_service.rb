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
    attr_accessor :checkout_session, :account, :stripe_event

    def initialize(checkout_session:, stripe_event:, account:)
      self.checkout_session = checkout_session
      self.stripe_event = stripe_event
      self.account = account
      super()
    end

    def call
      update_shop_revenue unless PaymentTransaction.find_by(
        stripe_checkout_session_id: expanded_checkout_session['id']
      )
      OrderFulfillment.call(
        payment_transaction: payment_transaction,
        user: customer
      )
      Rails.logger.info 'CheckoutSessionCompletedService success'
    end

    private

    def update_shop_revenue
      current_shop.update_revenue(
        expanded_checkout_session.amount_total,
        expanded_checkout_session.payment_intent.application_fee_amount
      )
    end

    def current_shop
      @current_shop ||= account.shop
    end

    def payment_transaction
      binding.pry
      @payment_transaction ||= PaymentTransaction.find_or_create_by!(
        stripe_checkout_session_id: expanded_checkout_session['id']
      ) do |pt|
        pt.account = account
        pt.user = customer
        pt.shop = account.shop
        pt.total_amount_with_tax = expanded_checkout_session.amount_total
        pt.total_amount_tax = expanded_checkout_session['total_details']['amount_tax'].to_i
        pt.total_amount_discount = expanded_checkout_session['total_details']['amount_discount'].to_i
        pt.total_amount_without_tax =
          pt.application_fee_amount = expanded_checkout_session.payment_intent.application_fee_amount
        pt.stripe_payment_intent = expanded_checkout_session.payment_intent
        pt.stripe_checkout_session = expanded_checkout_session
        pt.stripe_event = stripe_event
      end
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
