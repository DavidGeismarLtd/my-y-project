# updates shop revenue
# creates payment_transaction
# fulfills order
module Stripe
  class CreateProduct < ApplicationService
    attr_accessor :product, :account

    def initialize(product:)
      self.product = product
      self.account = product.account
      super()
    end

    def call
      stripe_product = Stripe::Product.create(
        stripe_product_params,
        { stripe_account: account.stripe_account['id'] }
      )
      update_column('stripe_product_id', stripe_product.id)
    end

    protected

    def stripe_product_params
      {
        name: product.stripe_product_name,
        description: product.stripe_product_description,
        images: [product.decorate.image_cover_url_with_fallbacks],
        url: Rails.application.routes.url_helpers.product_url(
          self,
          locale: account.default_locale,
          host: account.domain,
          domain: account.domain,
          subdomain: account.subdomain,
          port: Rails.env.development? ? 3000 : nil
        )
      }
    end
  end
end
