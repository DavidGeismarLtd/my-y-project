module Stripe
  class ReconcileProductsLearningItemsService < ApplicationService
    attr_accessor :metadata, :checkout_session_data

    def initialize(metadata, checkout_session_data)
      self.metadata = metadata
      self.checkout_session_data = checkout_session_data
      super()
    end

    def call
      reconciled_products_learning_items = []
      # fetch quantity from checkout_session_data based on stripe_price_id
      # from metadata
      metadata.each do |product_learning_item|
        product = ::Product.find_by(id: product_learning_item[:product_id])
        stripe_price_id = product_learning_item[:stripe_price_id]
        quantity = if product.acquisition_mode_tiered?
                      product_learning_item[:quantity]
                  elsif stripe_price_id.present?
                     checkout_session_data.find do |line_item|
                       line_item['price']['id'] == stripe_price_id
                     end.try(:[], 'quantity') || 1
                   else
                     product_learning_item[:quantity]
                   end
        reconciled_products_learning_items << product_learning_item.merge(quantity:)
      end
      reconciled_products_learning_items
    end
  end
end
