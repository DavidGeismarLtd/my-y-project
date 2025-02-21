module Stripe
  class CreateInvoiceService < ApplicationService
    include StripeSupport

    attr_accessor :invoice, :account

    def initialize(invoice:)
      self.invoice = invoice
      self.account = invoice.account
    end

    def call
      stripe_invoice = Stripe::Invoice.create(
        stripe_invoice_params,
        stripe_headers(account:, requested_mode: stripe_mode)
      )

      # to check if we can have both recurring & one time invoice items...
      # The price specified is set to `type=recurring` but this field only accepts prices with `type=one_time
      Stripe::Invoices::CreateInvoiceItemsService.call(
        invoice:,
        stripe_invoice:,
        stripe_mode:
      )

      finalize_stripe_invoice(stripe_invoice)
      invoice.update(stripe_invoice_id: stripe_invoice.id)
      ::Invoices::UpsertFromStripeService.call(
        stripe_invoice_id: stripe_invoice.id,
        originator: invoice,
        livemode: stripe_mode == 'live'
      )
      invoice.reload
      broadcast_invoice(invoice)
      # send_invoice_to_customer
    end

    private

    def finalize_stripe_invoice(stripe_invoice)
      ::Stripe::Invoice.finalize_invoice(
        stripe_invoice.id,
        {},
        stripe_headers(account:, requested_mode: stripe_mode)
      )
    end

    # when the invoice is successfully attached we should message action cable

    def broadcast_invoice(invoice)
      Turbo::StreamsChannel.broadcast_replace_to(
        "invoice_#{invoice.id}",
        target: "invoice_details_#{invoice.id}",
        partial: 'invoices/details',
        locals: { invoice:, account:}
      )
    end

    def stripe_invoice_params
      ::Stripe::Invoices::BuildParamsService.call(invoice:, stripe_mode:)
    end

    def stripe_mode
      # this should not be handled here
      # raise 'No Products for invoice' if products.empty?

      @stripe_mode ||= Stripe::PaymentModeService.call(products)
    end

    def products
      ::Product.find(
        invoice.line_items.pluck(:product_id)
      )
    end
  end
end
