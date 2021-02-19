# frozen_string_literal: true

# class responsible for syncing zedental programs with 360
class SyncStripeResources
  def self.call
    Stripe::Price.list.each do |price|
      stripe_product = Stripe::Product.retrieve(price.product)
      Product.create_or_update_from_stripe(stripe_product)
    end
  end
end
