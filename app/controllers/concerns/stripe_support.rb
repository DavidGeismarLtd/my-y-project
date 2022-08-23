module StripeSupport
  def stripe_platform_secret_key(account, payment_mode = nil)
    ENV.fetch(
      stripe_secret_key(account, payment_mode)
    )
  end

  def stripe_secret_key(account, payment_mode = nil)
    return 'STRIPE_PLATFORM_TEST_SECRET_KEY' if payment_mode == 'test'

    return 'STRIPE_PLATFORM_SECRET_KEY' if payment_mode == 'live'

    return 'STRIPE_PLATFORM_TEST_SECRET_KEY' if account.stripe_payment_mode_test?

    return 'STRIPE_PLATFORM_SECRET_KEY' if account.stripe_payment_mode_live?
  end
end
