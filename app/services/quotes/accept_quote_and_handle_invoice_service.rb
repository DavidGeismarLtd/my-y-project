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
        @stripe_quote = accept_stripe_quote
        update_quote_record
        invoice = quote.create_invoice_from_quote
        invoice.update(stripe_invoice_id: @stripe_quote.invoice)
        stripe_invoice = create_and_finalize_invoice
        Invoices::UpsertFromStripeService.call(
          stripe_invoice_id: stripe_invoice.id,
          originator: quote,
          livemode:
        )
      end
    end

    private

    def accept_stripe_quote
      Stripe::Quote.accept(
        quote.stripe_quote_id,
        {},
        { api_key: stripe_account_api_key }
      )
    end

    def update_quote_record
      quote.update!(stripe_data: @stripe_quote, status: :accepted)
    end

    def create_and_finalize_invoice
      stripe_invoice = update_stripe_invoice
      finalize_stripe_invoice(stripe_invoice)
    end

    def update_stripe_invoice
      Stripe::Invoice.update(
        @stripe_quote.invoice,
        invoice_update_params,
        { api_key: stripe_account_api_key }
      )
    end

    def finalize_stripe_invoice(stripe_invoice)
      Stripe::Invoice.finalize_invoice(
        stripe_invoice.id,
        {},
        { api_key: stripe_account_api_key }
      )
    end

    def invoice_update_params
      {
        auto_advance: true,
        collection_method: 'send_invoice',
        metadata: JSON.parse(@stripe_quote.metadata.to_s),
        days_until_due: 30
      }
    end
  end
end
