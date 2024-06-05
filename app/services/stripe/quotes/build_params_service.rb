module Stripe
  module Quotes
    class BuildParamsService < ApplicationService
      attr_reader :quote, :account, :stripe_mode

      def initialize(quote:, stripe_mode:)
        @quote = quote
        @account = quote.account
        @stripe_mode = stripe_mode
        super()
      end

      def call
        {
          customer: find_or_create_stripe_customer,
          line_items:,
          metadata: build_metadata
        }
      end

      private

      def line_items
        ::Stripe::Quotes::BuildLineItemsService.call(quote:, stripe_mode:)
      end

      def build_metadata
        {
          quote_id: quote.id,
          account_id: quote.account.id,
          user_locale: I18n.locale,
          user_id: quote.user.id,
          products: ::Stripe::Quotes::BuildMetadataService.call(quote:, stripe_mode:)
        }
      end

      def find_or_create_stripe_customer
        Stripe::FindOrCreateCustomerService.call(
          billing_detail: quote.billable.billing_detail,
          billable: quote.billable,
          stripe_mode:
        )
      end
    end
    # Custom error definition
  end
end
