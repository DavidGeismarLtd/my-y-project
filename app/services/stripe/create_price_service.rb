# updates shop revenue
# creates payment_transaction
# fulfills order
module Stripe
  class CreatePriceService < ApplicationService
    attr_accessor :product, :account

    def initialize(product:)
      self.product = product
      self.account = product.account
      super()
    end

    def call
      stripe_price = Stripe::Price.create(
        stripe_price_params,
        { stripe_account: account.stripe_account['id'] }
      )
      product.update_column('stripe_price_id', stripe_price.id)
    end

    protected

    def stripe_price_params
      return base_stripe_price_params unless product.stripe_checkout_mode_subscription?

      base_stripe_price_params.merge(subscription_stripe_price_params)
    end

    def base_stripe_price_params
      {
        unit_amount: unit_amount,
        currency: account.shop.currency,
        product: product.stripe_product_id,
        tax_behavior: tax_behavior
      }
    end

    def tax_behavior
      return 'exclusive' if product.price_without_tax_cents

      'inclusive'
    end

    def unit_amount
      return product.price_without_tax_cents if product.price_without_tax_cents

      product.price_cents
    end

    def subscription_stripe_price_params
      { recurring: { interval: product.price_recurring_interval } }
    end
  end
end
