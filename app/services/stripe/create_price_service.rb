# creates a stripe price
# when product is updated
# everytime a test version and a prod version
module Stripe
  class CreatePriceService < ApplicationService
    MODES = %w[test live].freeze
    include StripeSupport
    attr_accessor :product, :account

    def initialize(product:)
      self.product = product
      self.account = product.account
      super()
    end

    def call
      MODES.each(
        &method(:create_stripe_price)
      )
    end

    protected

    def create_stripe_price(mode)
      stripe_price = Stripe::Price.create(
        stripe_price_params(mode),
        {
          stripe_account: account.stripe_account['id'],
          api_key: stripe_platform_secret_key(account, mode)
        }
      )
      product.update_column("stripe_#{mode}_price_id", stripe_price.id)
    end

    def stripe_price_params(mode)
      return base_stripe_price_params(mode) unless product.stripe_checkout_mode_subscription?

      base_stripe_price_params(mode).merge(subscription_stripe_price_params)
    end

    def base_stripe_price_params(mode)
      {
        unit_amount: unit_amount,
        currency: account.shop.currency,
        product: product.send("stripe_#{mode}_product_id"),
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
