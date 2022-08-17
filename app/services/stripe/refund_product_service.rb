module Stripe
  class RefundProductService < ApplicationService
    include StripeSupport
    attr_accessor(
      :payment_transaction,
      :product,
      :learning_item,
      :user,
      :stripe_payment_intent_id,
      :account
    )

    def initialize(
      payment_transaction:,
      product:,
      learning_item:,
      user:
    )
      self.payment_transaction = payment_transaction
      self.product = product
      self.learning_item = learning_item
      self.user = user
      self.account = product.account
      self.stripe_payment_intent_id = payment_transaction.stripe_payment_intent['id']
      super()
    end

    def call
      create_refund_with_stripe!
      send_recap_email
    end

    protected

    def create_refund_with_stripe!
      @refund ||= ::Refund.create!(
        account: user.account,
        user: user,
        product: product,
        learning_item: learning_item,
        payment_transaction: payment_transaction,
        stripe_refund: stripe_refund
      )
    end

    def send_recap_email
      RefundCustomerMailer.with(
        refund: @refund
      ).recap.deliver
    end

    def stripe_refund
      Stripe.api_key = stripe_platform_secret_key(account)
      Stripe::Refund.create({
                              payment_intent: stripe_payment_intent_id
                            },
                            { stripe_account: account.stripe_account['id'] })
    end
  end
end
