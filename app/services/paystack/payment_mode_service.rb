module Paystack
  class PaymentModeMismatchError < StandardError; end

  class PaymentModeService < ApplicationService
    attr_accessor :products

    # returns either { plan: 'plan_id' } or { amount: INTEGER }
    # if products in different payment modes, raise PaymentModeMismatchError
    # if products ins subscription mode mixed with one-time payment mode, raise PaymentModeMismatchError
    def initialize(products)
      self.products = products
      super()
    end

    def call
      payment_mode = products.pluck(:stripe_payment_mode).uniq

      if payment_mode.count > 1
        raise PaymentModeMismatchError, 'you have products in your cart in different payment modes'
      end

      acquisition_mode = products.pluck(:acquisition_mode).uniq

      if acquisition_mode.count > 1
        raise PaymentModeMismatchError, 'you have products in your cart in different acquisition modes'
      end

      payment_mode.first
    end
  end
end
