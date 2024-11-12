# updates shop revenue
# creates payment_transaction
# fulfills order
module Stripe
  class CheckoutSessionCompletedService < ApplicationService
    include StripeSupport

    STRIPE_CHECKOUT_SESSION_EXPANDABLE_ITEMS = %w[
      line_items.data.price.product
      customer
      subscription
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
      update_shop_revenue if should_update_shop_revenue?
      if checkout_kind == 'budget_addition'
        create_training_budget_transaction!
      elsif checkout_session[:metadata][:payment_link_id]
        handle_post_payment_link
      else
        fulfill_order!
      end
      Rails.logger.info 'CheckoutSessionCompletedService success'
    end

    private

    def handle_post_payment_link
      ::HandlePostPaymentLinkService.call(
        payment_link_id: checkout_session[:metadata][:payment_link_id],
        payment_transaction:
      )
    end

    def should_update_shop_revenue?
      PaymentTransaction.find_by(
        stripe_checkout_session_id: expanded_checkout_session['id']
      ).nil? &&
        expanded_checkout_session.livemode &&
        expanded_checkout_session.mode != 'subscription'
    end

    def create_training_budget_transaction!
      TrainingBudgetTransaction.create!(
        account:,
        organization_id:,
        payment_transaction:,
        total_cents: requested_budget
      )
    end

    def fulfill_order!
      OrderFulfillmentService.call(
        payment_transaction:,
        user:
      )
    end

    def checkout_kind
      expanded_checkout_session.metadata[:kind]
    end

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
      @payment_transaction ||= PaymentTransaction.find_or_create_by!(
        stripe_checkout_session_id: expanded_checkout_session['id']
      ) do |pt|
        pt.account = account
        pt.user = user
        pt.shop = account.shop
        pt.organization_id = organization_id
        pt.total_with_tax_cents = expanded_checkout_session.amount_total.to_i
        pt.total_without_tax_cents = expanded_checkout_session.amount_subtotal
        pt.total_discount_cents = expanded_checkout_session.total_details['amount_discount'].to_i
        pt.total_tax_cents = expanded_checkout_session.total_details['amount_tax'].to_i
        pt.application_fee_amount = expanded_checkout_session.payment_intent.try(:[], 'application_fee_amount')&.to_i
        pt.stripe_payment_intent = expanded_checkout_session.payment_intent
        pt.stripe_checkout_session = expanded_checkout_session
        pt.stripe_event = stripe_event
        pt.mode = payment_transaction_mode
      end
    end

    def payment_transaction_mode
      expanded_checkout_session['id'].start_with?('cs_live') ? 'live' : 'test'
    end

    def user
      @user ||= (::User.find(checkout_session.metadata[:user_id]) if checkout_session.metadata[:user_id])
    end

    def organization_id
      @organization_id ||= checkout_session.metadata[:organization_id]
    end

    def requested_budget
      @requested_budget ||= checkout_session.metadata[:requested_budget].to_i
    end

    def expanded_checkout_session
      Rails.logger.info '----------------expanded_checkout_session------------------'
      Rails.logger.info "checkout_session_params : #{checkout_session_params}"
      Rails.logger.info "account_id : #{account.stripe_account['id']}"
      Rails.logger.info '-------------------------------------------------------------'
      @expanded_checkout_session ||= Stripe::Checkout::Session.retrieve(
        checkout_session_params,
        stripe_headers(account:, checkout_session:)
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
