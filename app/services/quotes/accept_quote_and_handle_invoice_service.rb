module Quotes
  class AcceptQuoteAndHandleInvoiceService < ApplicationService
    attr_accessor :quote, :stripe_account_api_key, :global_config, :livemode

    def initialize(quote:, stripe_account_api_key:)
      self.quote = quote
      self.stripe_account_api_key = stripe_account_api_key
      self.global_config = quote.account.global_config
      self.livemode = quote.stripe_data['livemode']
      super()
    end

    def call
      ActiveRecord::Base.transaction do
        accept_stripe_quote
        update_stripe_invoice_with_purchase_order_number if quote.purchase_order_number.present?
        create_invoice_from_quote
        send_stripe_invoice
        finalize_stripe_invoice
        update_invoice_from_stripe
      end
    end

    private

    def accept_stripe_quote
      @stripe_quote = AcceptStripeQuoteService.call(
        quote:,
        stripe_account_api_key:
      )
    end

    def create_invoice_from_quote
      invoice = quote.create_invoice_from_quote
      invoice.update!(stripe_invoice_id:)
    end

    def send_stripe_invoice
      SendStripeInvoiceService.call(
        stripe_invoice_id:,
        stripe_invoice_metadata: JSON.parse(@stripe_quote.metadata.to_s).merge(billing_reason: 'from_yunoo_accepted_quote'),
        stripe_account_api_key:
      )
    end

    def finalize_stripe_invoice
      ::Stripe::Invoice.finalize_invoice(
        stripe_invoice_id,
        {},
        { api_key: stripe_account_api_key }
      )
    end

    def update_invoice_from_stripe
      ::Invoices::UpsertFromStripeService.call(
        stripe_invoice_id:,
        originator: quote,
        livemode:
      )
    end

    def update_stripe_invoice_with_purchase_order_number
      ::Stripe::Invoice.update(
        stripe_invoice_id,
        {
          custom_fields: [{
            name: 'Purchase Order',
            value: quote.purchase_order_number
          }]
        },
        { api_key: stripe_account_api_key }
      )
    end

    def stripe_invoice_id
      @stripe_invoice_id ||= @stripe_quote.invoice
    end
  end
end
