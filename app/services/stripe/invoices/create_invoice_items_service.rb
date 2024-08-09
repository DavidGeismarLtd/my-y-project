module Stripe
  class MissingStripeInformationForProduct < StandardError; end

  module Invoices
    class CreateInvoiceItemsService < ApplicationService
      include StripeSupport
      attr_reader :invoice, :stripe_invoice, :stripe_mode, :account

      def initialize(invoice:, stripe_invoice:, stripe_mode:)
        @invoice = invoice
        @stripe_invoice = stripe_invoice
        @stripe_mode = stripe_mode
        @account = invoice.account
        super()
      end

      def call
        invoice.line_items.each do |invoice_item|
          create_stripe_invoice_item(invoice_item)
        end
      end

      private

      def create_stripe_invoice_item(invoice_item)
        Stripe::InvoiceItem.create(
          invoice_item_params(invoice_item),
          stripe_headers(account:, requested_mode: stripe_mode)
        )
      rescue ::Stripe::InvalidRequestError => e
        unless e.message.include?('The price specified is set to `type=recurring` but this field only accepts prices')
          raise e
        end
      end

      def invoice_item_params(invoice_item)
        {
          customer: stripe_invoice.customer,
          price: stripe_price_for(invoice_item),
          quantity: invoice_item.quantity,
          invoice: stripe_invoice.id
        }
      end

      def stripe_price_for(invoice_item)
        product = ::Product.find(invoice_item.product_id)
        stripe_price = product&.send("stripe_#{stripe_mode}_price_id")
        if stripe_price.nil?
          raise ::Stripe::MissingStripeInformationForProduct,
                "#{product.yunoo_title} - #{product.id} is missing stripe data to generate line_itemable"
        else
          stripe_price
        end
      end
    end
    # Custom error definition
  end
end
