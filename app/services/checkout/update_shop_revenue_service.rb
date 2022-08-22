module Checkout
  class UpdateShopRevenueService < ApplicationService
    attr_accessor :checkout_session

    def initialize(checkout_session)
      self.checkout_session = checkout_session
      super()
    end

    def call
      current_shop.update_revenue(
        checkout_session.amount_total,
        application_fee_amount
      )
    end

    private

    def application_fee_amount
      checkout_session.payment_intent.application_fee_amount
    end
  end
end
