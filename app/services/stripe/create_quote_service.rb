module Stripe
  class CreateQuoteService < ApplicationService
    include StripeSupport
    def initialize(quote:)
      @quote = quote
      super()
    end

    def call
      @quote.update!(stripe_quote_id: stripe_quote.id)
    end

    private

    def stripe_quote
      Stripe::Quote.create(
        stripe_quote_params,
        stripe_headers(account: @quote.account, requested_mode: stripe_mode)
      )
    end

    def stripe_quote_params
      {
        customer: find_or_create_stripe_customer,
        line_items:
      }
    end

    def line_items
      @quote.line_items.map do |line_item|
        product = ::Product.find(line_item.product_id)
        build_line_item(product, line_item.quantity)
      end
    end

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
        price_data: {
          product: product.send("stripe_#{stripe_mode}_product_id"),
          unit_amount_decimal: unit_amount_decimal(product, quantity),
          currency:
        }
      }
    end

    def unit_amount_based_on_volume(product)
      # should fetch in the tiers based on the volume required
      # and return the unit_amount
      unit_amount = product.price_tiers.each do |tier|
        # if tier max is nil it means it's the last tier
        # and we should return the unit_amount
        return tier['price_without_tax_cents'] if tier['max'].nil?
        return tier['price_without_tax_cents'] if tier['min'] <= quantity.to_i && quantity.to_i <= tier['max']
      end
      return unit_amount if unit_amount

      raise 'No tier found'
    end

    def find_or_create_stripe_customer
      Stripe::FindOrCreateCustomerFromEmailService.call(
        user_email: @quote.email,
        user_full_name: @quote.full_name,
        account: @quote.account,
        stripe_mode:
      )
    end

    def stripe_mode
      Stripe::PaymentModeService.call(
        products
      )
    end

    def products
      ::Product.find(
        @quote.line_items.pluck(:product_id)
      )
    end
  end
end
