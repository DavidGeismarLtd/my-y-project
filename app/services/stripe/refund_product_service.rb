# refunds learner when registration to a learning item fails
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
        user:,
        product:,
        learning_item:,
        payment_transaction:,
        stripe_refund:
      )
    end

    def send_recap_email
      RefundCustomerMailer.with(
        refund: @refund
      ).recap.deliver_later
    end

    def stripe_refund
      Stripe::Refund.create({
                              payment_intent: stripe_payment_intent_id
                            },
                            stripe_headers(account:))
    end
  end
end
