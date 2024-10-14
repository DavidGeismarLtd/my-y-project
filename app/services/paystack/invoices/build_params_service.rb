module Paystack
  module Invoices
    class BuildParamsService < ApplicationService
      attr_reader :invoice, :account, :paystack_mode

      def initialize(invoice:, paystack_mode:)
        @invoice = invoice
        @account = invoice.account
        @paystack_mode = paystack_mode
        super()
      end

      def call
        {
          customer: find_or_create_paystack_customer,
          metadata: build_metadata,
          currency: account.default_currency_code,
          line_items:
        }
      end

      private

      def line_items
        invoice.line_items.map do |line_item|
          product = ::Product.find(line_item.product_id)
          build_line_item(product, line_item.quantity)
        end
      end

      def build_line_item(product, quantity)
        {
          name: product.yunoo_title,
          amount: product.default_price_without_tax_cents,
          quantity:
        }
      end

      def build_metadata
        {
          account_id: invoice.account.id,
          user_locale: I18n.locale,
          user_id: invoice.user.id,
          products: ::Paystack::BuildProductsMetadataService.call(line_itemable: invoice, paystack_mode:)
        }
      end

      def find_or_create_paystack_customer
        Paystack::FindOrCreateCustomerService.call(
          billable: invoice.billable,
          paystack_mode:
        )
      end
    end
    # Custom error definition
  end
end
