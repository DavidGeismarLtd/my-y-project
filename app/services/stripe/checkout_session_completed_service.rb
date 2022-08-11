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
    attr_accessor(
      :checkout_session,
      :account,
      :stripe_event,
      :organization_id,
      :requested_budget,
      :shop,
      :checkout_kind,
      :customer
    )

    def initialize(checkout_session:, stripe_event:, account:)
      self.checkout_session = checkout_session
      self.stripe_event = stripe_event
      self.account = account
      self.organization_id = checkout_session.metadata[:organization_id]
      self.requested_budget = checkout_session.metadata[:requested_budget].to_i
      self.shop = account.shop
      self.checkout_kind = checkout_session.metadata[:kind]
      self.customer = ::User.find(checkout_session.metadata[:user_id])
      super()
    end

    def call
      update_shop_revenue unless payment_transaction_already_processed?
      if checkout_kind == 'budget_addition'
        create_budget_transaction!
      else
        fullfil_order
      end

      Rails.logger.info 'CheckoutSessionCompletedService success'
    end

    private

    def payment_transaction_already_processed?
      PaymentTransaction.find_by(
        stripe_checkout_session_id: expanded_checkout_session['id']
      )
    end

    def fullfil_order
      OrderFulfillment.call(
        payment_transaction: payment_transaction,
        user: customer
      )
    end

    def update_shop_revenue
      shop.update_revenue(
        expanded_checkout_session.amount_total,
        expanded_checkout_session.payment_intent.application_fee_amount
      )
    end

    def create_budget_transaction!
      TrainingBudgetTransaction.create!(
        account: account,
        organization_id: organization_id,
        payment_transaction: payment_transaction,
        total_cents: requested_budget
      )
    end

    def payment_transaction
      @payment_transaction ||= PaymentTransaction.find_or_create_by!(
        stripe_checkout_session_id: expanded_checkout_session['id']
      ) do |pt|
        pt.account = account
        pt.user = customer
        pt.shop = shop
        pt.amount = expanded_checkout_session.amount_total
        pt.application_fee_amount = expanded_checkout_session.payment_intent.application_fee_amount
        pt.stripe_payment_intent = expanded_checkout_session.payment_intent
        pt.stripe_checkout_session = expanded_checkout_session
        pt.stripe_event = stripe_event
      end
    end

    def expanded_checkout_session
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
