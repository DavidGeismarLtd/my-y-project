module Paystack
  class BuildProductsMetadataService < ApplicationService
    attr_accessor :line_itemable, :account, :paystack_mode

    def initialize(line_itemable:, paystack_mode:)
      self.line_itemable = line_itemable
      self.account = line_itemable.account
      self.paystack_mode = paystack_mode
    end

    def call
      line_itemable.line_items.map do |line_item|
        build_line_item(line_item)
      end.to_json
    end

    private

    def build_line_item(line_item)
      product = ::Product.find(line_item.product_id)
      {
        product_id: line_item.product_id,
        learning_item_global_id: product.learning_item_global_id,
        quantity: line_item.quantity
      }
    end
  end
end
