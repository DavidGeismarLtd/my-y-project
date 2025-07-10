# frozen_string_literal: true

module Stripe
  module YunooExceptions
    class HandleInvalidRequestErrorMessageService < ApplicationService
      MISMATCH_KEY_ERROR_MESSAGE = 'was a test account created with a testmode key, and therefore can only be used with testmode keys.'
      LIVEMODE_KEY_FOR_TEST_MODE_OBJECT_ERROR_MESSAGE = 'a similar object exists in test mode, but a live mode key was used to make this request.'
      CART_TOTAL_AMOUNT_EXCEED_ERROR_MESSAGE = "The Checkout Session's total amount due must be no more than €10,000.00 EUR for the provided payment method types."
      DIFFERENT_PRODUCT_PAYMENT_MODE_IN_CART_MESSAGE = 'you have products in your cart in different payment modes'
      attr_accessor :message

      def initialize(message)
        self.message = message
      end

      def call
        if message.include?(MISMATCH_KEY_ERROR_MESSAGE)
          I18n.t('checkout.errors.stripe.live_key_for_test_account_mismatch')
        elsif message.include?(LIVEMODE_KEY_FOR_TEST_MODE_OBJECT_ERROR_MESSAGE)
          I18n.t('checkout.errors.stripe.live_key_for_test_user_mismatch')
        elsif message.include?(CART_TOTAL_AMOUNT_EXCEED_ERROR_MESSAGE)
          I18n.t('checkout.errors.stripe.cart_total_max_amount_exceeded')
        elsif message.include?(DIFFERENT_PRODUCT_PAYMENT_MODE_IN_CART_MESSAGE)
          I18n.t('checkout.errors.stripe.payment_mode_mismatch_error')
        else
          I18n.t('checkout.errors.stripe.invalid_request', error: message)
        end
      end
    end
  end
end
