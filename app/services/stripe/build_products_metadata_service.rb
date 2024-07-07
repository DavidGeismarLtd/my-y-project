module Stripe
  class MissingStripeInformationForProduct < StandardError; end

  class BuildProductsMetadataService < ApplicationService
    attr_accessor :line_itemable, :account, :stripe_mode

    def initialize(line_itemable:, stripe_mode:)
      self.line_itemable = line_itemable
      self.account = line_itemable.account
      self.stripe_mode = stripe_mode
    end

    def call
      line_itemable.line_items.map do |line_item|
        build_line_item(line_item)
      end.to_json
    end

    private

    def build_line_item(line_item)
      product = ::Product.find(line_item.product_id)

      if product&.send("stripe_#{stripe_mode}_price_id").nil?
        raise MissingStripeInformationForProduct,
              "#{product.yunoo_title} - #{product.id} is missing stripe data to generate line_itemable"
      end

      {
        product_id: line_item.product_id,
        learning_item_global_id: product.learning_item_global_id,
        quantity: line_item.quantity
      }
    end
  end
end
