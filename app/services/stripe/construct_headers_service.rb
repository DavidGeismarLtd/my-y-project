module Stripe
  class ConstructHeadersService < ApplicationService
    attr_accessor :account, :checkout_session, :requested_mode

    # sets up the headers for the Stripe API calls
    # sets up for a specific account if provided
    # otherwise sets up for the platform account
    def initialize(account: nil, checkout_session: nil, requested_mode: nil)
      self.account = account
      self.checkout_session = checkout_session
      self.requested_mode = requested_mode
    end

    def call
      {
        stripe_account: account.stripe_account['id'],
        api_key: stripe_secret_key
      }
    end

    private

    def stripe_account_id
      return account.stripe_account['id'] if account

      platform_stripe_account_id
    end

    def platform_stripe_account_id
      ENV.fetch('STRIPE_PLATFORM_ACCOUNT_ID')
    end

    def stripe_secret_key
      if account.stripe_account_kind_connected?
        stripe_platform_secret_key
      else
        stripe_standard_account_secret_key
      end
    end

    def stripe_platform_secret_key
      ENV.fetch(stripe_platform_secret_key_env_var)
    end

    def stripe_platform_secret_key_env_var
      return 'STRIPE_PLATFORM_TEST_SECRET_KEY' if account.stripe_account_mode_test? || !Rails.env.production?

      case payment_mode
      when 'test'
        'STRIPE_PLATFORM_TEST_SECRET_KEY'
      when 'live'
        'STRIPE_PLATFORM_SECRET_KEY'
      end
    end

    def stripe_standard_account_secret_key
      account.global_config.send("#{payment_mode}_stripe_account_api_key")
    end

    # this is to clarify
    # should be only requested_mode or account_mode
    def payment_mode
      return requested_mode if requested_mode

      return checkout_session_mode if checkout_session

      account_mode
    end

    def account_mode
      return 'test' if account.stripe_platform_test_secret_key?

      'live'
    end

    def checkout_session_mode
      return 'test' if checkout_session['id'].starts_with?('cs_test')

      'live'
    end
  end
end
