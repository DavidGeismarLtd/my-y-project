# updates shop revenue
# creates payment_transaction
# fulfills order
# for every stripe item we create a test version
# and a production version
module Stripe
  class CreateUpdateProductService < ApplicationService
    MODES = %w[test live].freeze
    include StripeSupport
    attr_accessor :product, :account

    def initialize(product:)
      self.product = product
      self.account = product.account
      puts("product_id: #{product.id}")
      puts("account: #{account}")
      super()
    end

    def call
      MODES.each(
        &method(:create_or_update_product)
      )
    end

    protected

    def create_or_update_product(mode)
      if product.send("stripe_#{mode}_product_id")
        update_stripe_product(mode)
      else
        create_stripe_product(mode)
      end
    end

    def create_stripe_product(mode)
      stripe_product = Stripe::Product.create(
        stripe_product_params,
        {
          stripe_account: account.stripe_account['id'],
          api_key: stripe_platform_secret_key(account, mode)
        }
      )
      product.update_column("stripe_#{mode}_product_id", stripe_product.id)
    end

    def update_stripe_product(mode)
      Stripe::Product.update(
        product.send("stripe_#{mode}_product_id"),
        stripe_product_params,
        {
          stripe_account: account.stripe_account['id'],
          api_key: stripe_platform_secret_key(account, mode)
        }
      )
    end

    def stripe_product_params
      {
        name: product.stripe_product_name,
        description: product.stripe_product_description,
        images: [product.decorate.image_cover_url_with_fallbacks],
        url: product_url
      }
    end

    def product_url
      puts("default_locale: #{account.default_locale}")
      Rails.application.routes.url_helpers.product_url(
        product,
        locale: account.default_locale,
        host: account.domain,
        domain: account.domain,
        subdomain: account.subdomain,
        port: Rails.env.development? ? 3000 : nil
      )
    end
  end
end
