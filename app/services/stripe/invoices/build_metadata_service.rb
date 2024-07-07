module Stripe
  module Invoices
    class BuildMetadataService < ApplicationService
      attr_accessor :invoice, :account, :stripe_mode

      def initialize(invoice:, stripe_mode:)
        self.invoice = invoice
        self.account = invoice.account
        self.stripe_mode = stripe_mode
      end

      def call
        invoice.line_items.map do |line_item|
          build_line_item(line_item)
        end.to_json
      end

      private

      def build_line_item(line_item)
        product = ::Product.find(line_item.product_id)

        if product&.send("stripe_#{stripe_mode}_price_id").nil?
          raise MissingStripeInformationForProduct,
                "#{product.yunoo_title} - #{product.id} is missing stripe data to generate invoice"
        end

        {
          product_id: line_item.product_id,
          learning_item_global_id: product.learning_item_global_id,
          quantity: line_item.quantity
        }
      end
    end
  end
end
