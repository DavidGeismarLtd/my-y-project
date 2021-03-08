# frozen_string_literal: true

# class responsible for syncing ecommerce-premium programs with 360
class SyncStripeResources
  def self.call
    Price.import_from_stripe.each do |stripe_price|
      stripe_product = Stripe::Product.retrieve(stripe_price.product)
      next unless stripe_product

      product = Product.create_or_update_from_stripe(
        stripe_product
      )
      Price.create_or_update_from_stripe(
        stripe_price,
        product
      )
    end
  end
end
