Stripe.api_version = '2020-08-27'
# default should be prod mode
Stripe.api_key = ENV.fetch('STRIPE_PLATFORM_SECRET_KEY')
