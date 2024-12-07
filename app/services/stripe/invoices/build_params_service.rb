module Stripe
  module Invoices
    class BuildParamsService < ApplicationService
      attr_reader :invoice, :account, :stripe_mode

      def initialize(invoice:, stripe_mode:)
        @invoice = invoice
        @account = invoice.account
        @stripe_mode = stripe_mode
        super()
      end

      def call
        params = base_invoice_params
        params.merge!(purchase_order_params) if invoice.purchase_order_number.present?

        params
      end

      private

      def base_invoice_params
        {
          customer: find_or_create_stripe_customer,
          pending_invoice_items_behavior: 'exclude',
          metadata: build_metadata,
          currency: account.default_currency_code
        }
      end

      def purchase_order_params
        {
          custom_fields: [{
            name: 'Purchase Order',
            value: invoice.purchase_order_number
          }]
        }
      end

      def build_metadata
        {
          account_id: invoice.account.id,
          user_locale: I18n.locale,
          user_id: invoice.user.id,
          billing_reason: 'from_yunoo_invoice_request',
          products: ::Stripe::BuildProductsMetadataService.call(line_itemable: invoice, stripe_mode:)
        }
      end

      def find_or_create_stripe_customer
        Stripe::FindOrCreateCustomerService.call(
          billable: invoice.billable,
          stripe_mode:
        )
      end
    end
    # Custom error definition
  end
end
