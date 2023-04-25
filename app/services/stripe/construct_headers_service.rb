module Stripe
  class ConstructHeadersService < ApplicationService
    attr_accessor :account, :checkout_session, :requested_mode

    def initialize(account:, checkout_session: nil, requested_mode: nil)
      self.account = account
      self.checkout_session = checkout_session
      self.requested_mode = requested_mode
    end

    def call
      {
        stripe_account: account.stripe_account['id'],
        api_key: ENV.fetch(stripe_platform_secret_key)
      }
    end

    private

    def stripe_platform_secret_key
      return 'STRIPE_PLATFORM_TEST_SECRET_KEY' if payment_mode == 'test'

      return 'STRIPE_PLATFORM_SECRET_KEY' if payment_mode == 'live'

      return 'STRIPE_PLATFORM_TEST_SECRET_KEY' if account.stripe_platform_test_secret_key?

      return 'STRIPE_PLATFORM_SECRET_KEY' if account.stripe_platform_live_secret_key?
    end

    def payment_mode
      return requested_mode if requested_mode

      return unless checkout_session

      checkout_session['id'].starts_with?('cs_test') ? 'test' : 'live'
    end
  end
end
