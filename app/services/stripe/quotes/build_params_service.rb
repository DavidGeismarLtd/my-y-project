module Stripe
  module Quotes
    class BuildParamsService < ApplicationService
      attr_accessor :quote, :account, :stripe_mode

      def initialize(quote:, stripe_mode:)
        self.quote = quote
        self.account = quote.account
        self.stripe_mode = stripe_mode
        super()
      end

      def call
        {
          customer: find_or_create_stripe_customer,
          line_items:,
          metadata: build_metadata,
          subscription_data: {
            metadata: build_metadata
          }
        }
      end

      private

      def line_items
        ::Stripe::BuildLineItemsService.call(line_itemable: quote, stripe_mode:)
      end

      def custom_fields_params
        return unless billable.is_a?(Organization) || billing_detail.company_name.present?

        {
          custom_fields: [{
            name: 'Contact Person',
            value: "#{billing_detail.contact_first_name} #{billing_detail.contact_last_name}"
          }]
        }
      end

      def build_metadata
        {
          quote_id: quote.id,
          account_id: quote.account.id,
          user_locale: I18n.locale,
          user_id: quote.user.id,
          # iso_currency_code
          currency: quote.currency,
          products: ::Stripe::BuildProductsMetadataService.call(line_itemable: quote, stripe_mode:)
        }
      end

      def find_or_create_stripe_customer
        Stripe::FindOrCreateCustomerService.call(
          billable: quote.billable,
          stripe_mode:
        )
      end
    end
    # Custom error definition
  end
end
