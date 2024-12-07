module Quotes
  # why are we using this ?
  class SendStripeInvoiceService < ApplicationService
    attr_accessor :stripe_invoice_id, :stripe_account_api_key, :stripe_invoice_metadata

    def initialize(stripe_invoice_id:, stripe_invoice_metadata:, stripe_account_api_key:)
      self.stripe_invoice_id = stripe_invoice_id
      self.stripe_account_api_key = stripe_account_api_key
      self.stripe_invoice_metadata = stripe_invoice_metadata
    end

    def call
      ::Stripe::Invoice.update(
        stripe_invoice_id,
        invoice_update_params,
        { api_key: stripe_account_api_key }
      )
    end

    private

    def invoice_update_params
      {
        auto_advance: true,
        collection_method: 'send_invoice',
        metadata: stripe_invoice_metadata,
        days_until_due: 30
      }
    end
  end
end
