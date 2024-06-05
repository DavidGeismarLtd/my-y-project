module Stripe
  module Quotes
    class MissingStripeInformationForProduct < StandardError; end

    class BuildLineItemsService < ApplicationService
      include StripeSupport
      attr_accessor(
        :quote,
        :account,
        :stripe_mode
      )

      def initialize(quote:, stripe_mode:)
        self.quote = quote
        self.account = quote.account
        self.stripe_mode = stripe_mode
        super()
      end

      def call
        quote.line_items.map do |line_item|
          product = ::Product.find(line_item.product_id)
          if product&.send("stripe_#{stripe_mode}_price_id").nil?
            raise MissingStripeInformationForProduct,
                  "#{product.yunoo_title} - #{product.id} is missing stripe data to generate quote"
          end

          build_line_item(product, line_item.quantity)
        end.compact
      end

      private

      def build_line_item(product, quantity)
        if product.acquisition_mode_tiered?
          volume_params(product, quantity)
        else
          payment_params(product, quantity)
        end
      end

      def payment_params(product, quantity)
        {
          price: product.send("stripe_#{stripe_mode}_price_id"),
          quantity:
        }
      end

      def volume_params(product, quantity)
        {
          quantity:,
          price_data: {
            product: product.send("stripe_#{stripe_mode}_product_id"),
            unit_amount_decimal: unit_amount_based_on_volume(product, quantity),
            currency: account.default_currency_code
          }
        }
      end

      def unit_amount_based_on_volume(product, quantity)
        unit_amount = Stripe::Quotes::UnitAmountCalculator.call(product:, quantity:)
        {
          quantity:,
          price_data: {
            product: product.send("stripe_#{stripe_mode}_product_id"),
            unit_amount_decimal: unit_amount,
            currency: account.default_currency_code
          }
        }
      end
    end
  end
end
