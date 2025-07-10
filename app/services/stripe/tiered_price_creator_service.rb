module Stripe
  class TieredPriceCreatorService < ApplicationService
    include StripeSupport
    attr_accessor :product, :account, :mode

    def initialize(product, mode)
      self.product = product
      self.account = product.account
      self.mode = mode
    end

    def call
      new_price_tiers = []
      price = create_price_tiers
      product.update_column("stripe_#{mode}_price_id", price.id)
    end

    private

    def create_price_tiers
      Stripe::Price.create(
        {
          currency: account.default_currency_code,
          product: product.send("stripe_#{mode}_product_id"),
          billing_scheme: 'tiered',
          # replace with billing interval
          recurring: { interval: product.price_recurring_interval },
          tiers_mode: 'volume',
          tiers: build_stripe_tiers,
          tax_behavior: 'exclusive'
        },
        stripe_headers(account:, requested_mode: mode)
      )
    end

    def build_stripe_tiers
      product.ordered_price_tiers.each_with_object([]).with_index do |(tier, stripe_tiers), index|
        max = index == product.price_tiers.length - 1 ? 'inf' : tier.max
        stripe_tiers << { unit_amount: tier.price_without_tax_cents, up_to: max }
      end
    end
  end
end
