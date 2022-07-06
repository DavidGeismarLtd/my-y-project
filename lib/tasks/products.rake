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
  desc 'headline as short description'
  task migrate_headline_as_short_description: :environment do
    Product.find_each do |product|
      product.short_description = product.headline
      product.save
    end
  end
  
  desc 'copy header_video to main_video - all locales'
  task migrate_header_video_into_main_video: :environment do
    locales = Language.pluck(:code)

    Product.all.each do |product|
      locales.each do |locale|
        att = "header_video_#{locale}".to_sym
        next unless product.respond_to?(att) && product.send(att).present?

        product.update "main_video_#{locale}".to_sym => product.send(att)
      end
    end
  end
end
