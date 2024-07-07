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
        {
          customer: find_or_create_stripe_customer,
          pending_invoice_items_behavior: 'exclude',
          metadata: build_metadata,
          currency: account.default_currency_code
        }
      end

      private

      # contact email & contact phone
      def custom_fields_params
        return unless billing_detail.billable_kind_company?

        {
          custom_fields: [{
            name: 'Contact Person',
            value: "#{billing_detail.contact_first_name} #{billing_detail.contact_last_name}"
          },
                          {
                            name: 'Contact Email',
                            value: billing_detail.contact_email
                          },
                          {
                            name: 'Contact Phone',
                            value: billing_detail.contact_phone
                          }]
        }
      end

      def build_metadata
        {
          account_id: invoice.account.id,
          user_locale: I18n.locale,
          user_id: invoice.user.id,
          products: ::Stripe::BuildProductsMetadataService.call(line_itemable: invoice, stripe_mode:)
        }
      end

      def find_or_create_stripe_customer
        Stripe::FindOrCreateCustomerService.call(
          billing_detail: invoice.billable.billing_detail,
          billable: invoice.billable,
          stripe_mode:
        )
      end
    end
    # Custom error definition
  end
end
