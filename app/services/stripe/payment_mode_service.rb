module Stripe
  class PaymentModeMismatchError < StandardError; end

  class PaymentModeService < ApplicationService
    attr_accessor :products

    def initialize(products)
      self.products = products
      super()
    end

    def call
      payment_mode = products.pluck(:stripe_payment_mode).uniq

      if payment_mode.count > 1
        raise PaymentModeMismatchError, 'you have products in your cart in different payment modes'
      end

      payment_mode.first
    end
  end
end
