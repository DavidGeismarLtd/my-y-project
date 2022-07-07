module Stripe
  class RefundProductService < ApplicationService
    include StripeSupport
    def initialize(
      payment_transaction_id:,
      product_id:,
      learning_item_global_id:,
      user_id:
    )

      @payment_transaction_id = payment_transaction_id
      @product_id = product_id
      @learning_item_global_id = learning_item_global_id
      @user_id = user_id
    end

    def call
      refund = ::Refund.create!(
        account: user.account,
        user: user,
        product: product,
        learning_item: learning_item,
        payment_transaction: payment_transaction,
        stripe_refund: stripe_refund
      )
      RefundCustomerMailer.with(
        refund: refund
      ).recap.deliver
    end

    private

    def stripe_refund
      Stripe.api_key = stripe_platform_secret_key(account)
      Stripe::Refund.create({
                              payment_intent: payment_intent_id
                            },
                            { stripe_account: account.stripe_account['id'] })
    end

    def payment_intent_id
      @payment_intent ||= payment_transaction.stripe_payment_intent['id']
    end

    def account
      @account ||= product.account
    end

    def product
      @product ||= ::Product.find(@product_id)
    end

    def learning_item
      @learning_item ||= GlobalID::Locator.locate @learning_item_global_id
    end

    def user
      @user ||= ::User.find(@user_id)
    end

    def payment_transaction
      @payment_transaction ||= ::PaymentTransaction.find(@payment_transaction_id)
    end
  end
end
