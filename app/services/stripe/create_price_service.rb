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
        stripe_headers(account:, requested_mode: mode)
      )
      product.update_column("stripe_#{mode}_price_id", stripe_price.id)
    end

    def stripe_price_params(mode)
      stripe_params = base_stripe_price_params(mode)

      stripe_params.merge!(currency_options_params) if account.multicurrency?

      return stripe_params unless product.stripe_checkout_mode_subscription?

      stripe_params.merge(subscription_stripe_price_params)
    end

    def base_stripe_price_params(mode)
      {
        unit_amount:,
        currency: account.default_currency_code,
        product: product.send("stripe_#{mode}_product_id"),
        tax_behavior:
      }
    end

    def currency_options_params
      {
        currency_options: build_currency_options_params
      }
    end

    def build_currency_options_params
      currency_options_params = {}
      price_cents_currencies = if product.price_cents_currencies.is_a?(Hash)
                                 product.price_cents_currencies
                               else
                                 JSON.parse(product.price_cents_currencies)
                               end
      price_cents_currencies.each do |currency, price_config|
        next if price_config['price_without_tax_cents'].blank?

        currency_options_params[currency.downcase] = {
          unit_amount: price_config['price_without_tax_cents'],
          tax_behavior:
        }
      end
      currency_options_params
    end

    def tax_behavior
      return 'exclusive' if product.default_price_without_tax_cents

      'inclusive'
    end

    def unit_amount
      return product.default_price_without_tax_cents if product.default_price_without_tax_cents

      product.default_price_with_tax_cents
    end

    def subscription_stripe_price_params
      { recurring: { interval: product.price_recurring_interval } }
    end
  end
end
