# frozen_string_literal: true

# TODO: RUN AFTER STRIPE_PRODUCTS_DEPLOYMENT
namespace :products do
  desc 'update products on stripe'
  task regenerate_for_stripe: :environment do
    include StripeSupport
    Product.where.not(stripe_price_id: nil).find_each do |product|
      Stripe.api_key = stripe_platform_secret_key(product.account)
      Stripe::Price.update(
        product.stripe_price_id,
        {
          tax_behavior: 'inclusive'
        },
        { stripe_account: product.account.stripe_account['id'] }
      )
    end
  end
end
