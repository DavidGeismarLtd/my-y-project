# updates shop revenue
# creates payment_transaction
# fulfills order
module Stripe
  class CreatePrice < ApplicationService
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
      update_column('stripe_price_id', stripe_price.id)
    end

    protected

    def stripe_price_params
      return base_stripe_price_params unless stripe_checkout_mode_subscription?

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

    def unit_amount
      return price_without_tax_cents if price_without_tax_cents.positive?

      return price_cents if price_cents.positive?

      raise Error
    end

    def subscription_stripe_price_params
      { recurring: { interval: price_recurring_interval } }
    end

    def tax_behavior
      return 'exclusive' if price_without_tax_cents.positive?

      'inclusive'
    end
  end
end
