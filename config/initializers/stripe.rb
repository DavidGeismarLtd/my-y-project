Stripe.api_version = '2020-08-27'
# default should be prod mode
api_key = Rails.env.production? ? 'STRIPE_PLATFORM_SECRET_KEY' : 'STRIPE_PLATFORM_TEST_SECRET_KEY'
Stripe.api_key = ENV.fetch(api_key)
