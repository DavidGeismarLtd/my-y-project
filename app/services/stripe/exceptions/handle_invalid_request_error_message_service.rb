# frozen_string_literal: true

module Stripe
  module Exceptions
    class HandleInvalidRequestErrorMessageService < ApplicationService
      attr_reader :message

      def initialize(message)
        @message = message
      end

      def call
        if message.include?('was a test account created with a testmode key, and therefore can only be used with testmode keys.')
          I18n.t('checkout.errors.stripe.live_key_for_test_account_mismatch')
        elsif message.include?('a similar object exists in test mode, but a live mode key was used to make this request.')
          I18n.t('checkout.errors.stripe.live_key_for_test_user_mismatch')
        elsif message.include?("The Checkout Session's total amount due must be no more than €10,000.00 EUR for the provided payment method types.")
          "The Checkout Session's total amount due must be no more than €10,000.00 EUR for the provided payment method types."
        else
          I18n.t('checkout.errors.stripe.invalid_request', error: message)
        end
      end
    end
  end
end
