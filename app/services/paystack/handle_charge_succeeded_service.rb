# updates shop revenue
# creates payment_transaction
# fulfills order
module Paystack
  class HandleChargeSucceededService < ApplicationService
    include StripeSupport

    attr_accessor :account, :paystack_event

    def initialize(paystack_event:, account:)
      self.paystack_event = paystack_event
      self.account = account
      super()
    end

    def call
      update_shop_revenue
      if checkout_kind == 'budget_addition'
        create_training_budget_transaction!
      elsif payment_metadata[:payment_link_id]
        ::HandlePostPaymentLinkService.call(
          payment_link_id: payment_metadata[:payment_link_id],
          payment_transaction:
        )
      else
        fulfill_order!
      end
      Rails.logger.info 'CheckoutSessionCompletedService success'
    end

    private

    def payment_metadata
      @payment_metadata ||= transaction_data['metadata'].with_indifferent_access
    end

    def checkout_kind
      @checkout_kind ||= payment_metadata[:kind]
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

    def update_shop_revenue
      current_shop.update_revenue(
        transaction_data['amount'].to_i,
        0
      )
    end

    def transaction_data
      @transaction_data ||= paystack_event.data['data']
    end

    def current_shop
      @current_shop ||= account.shop
    end

    def payment_transaction
      @payment_transaction ||= PaymentTransaction.find_or_create_by!(
        # paystack_charge_id
        stripe_checkout_session_id: transaction_data['id']
      ) do |pt|
        pt.account = account
        pt.user = user
        pt.shop = account.shop
        pt.organization_id = organization_id
        pt.total_with_tax_cents = transaction_data['amount'].to_i
        pt.total_without_tax_cents = transaction_data['amount']
        pt.total_discount_cents = 0
        pt.total_tax_cents = 0
        pt.application_fee_amount = 0
        pt.paystack_event = paystack_event
        pt.paystack_data = transaction_data
        pt.mode = payment_transaction_mode
      end
    end

    def payment_transaction_mode
      # not sure how to know that from webhook data
      @payment_transaction_mode ||= paystack_event.data['data']['domain']
    end

    def user
      @user ||= (::User.find(payment_metadata[:user_id]) if payment_metadata[:user_id])
    end

    def organization_id
      @organization_id ||= payment_metadata[:organization_id]
    end

    def requested_budget
      @requested_budget ||= payment_metadata[:requested_budget].to_i
    end
  end
end
