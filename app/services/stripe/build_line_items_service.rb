module Stripe
  class MissingStripeInformationForProduct < StandardError; end

  class BuildLineItemsService < ApplicationService
    include StripeSupport
    attr_accessor(
      :line_itemable,
      :account,
      :stripe_mode
    )

    # line_itemable can be an invoice or a quote
    def initialize(line_itemable:, stripe_mode:)
      self.line_itemable = line_itemable
      self.account = line_itemable.account
      self.stripe_mode = stripe_mode
      super()
    end

    def call
      line_itemable.line_items.map do |line_item|
        product = ::Product.find(line_item.product_id)
        if product&.send("stripe_#{stripe_mode}_price_id").nil?
          raise MissingStripeInformationForProduct,
                "#{product.yunoo_title} - #{product.id} is missing stripe data to generate line_itemable"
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
      # quotes -> lineitemable
      unit_amount = Products::TieredUnitAmountCalculator.call(product:, quantity:)
    end
  end
end
