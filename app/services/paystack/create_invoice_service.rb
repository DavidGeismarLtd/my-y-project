module Paystack
  class CreateInvoiceService < ApplicationService
    attr_accessor :invoice, :account

    def initialize(invoice:)
      self.invoice = invoice
      self.account = invoice.account
    end

    def call
      # creates a payment request via Paystack client
      paystack_invoice = paystack_client.create_payment_request(
        paystack_invoice_params
      )

      # updates the invoice with Paystack invoice ID
      invoice.update(paystack_invoice_id: paystack_invoice.id)
      ::Invoices::UpsertFromPaystackService.call(
        paystack_invoice_id: paystack_invoice.id,
        originator: invoice,
        livemode: paystack_mode == 'live'
      )
      invoice.reload
      broadcast_invoice(invoice)
      # send_invoice_to_customer
    end

    def products
      ::Product.find(
        invoice.line_items.pluck(:product_id)
      )
    end

    private

    # when the invoice is successfully attached we should message action cable
    def broadcast_invoice(invoice)
      Turbo::StreamsChannel.broadcast_replace_to(
        "invoice_#{invoice.id}",
        target: "invoice_details_#{invoice.id}",
        partial: 'invoices/details',
        locals: { invoice:, account: }
      )
    end

    def paystack_invoice_params
      ::Paystack::Invoices::BuildParamsService.call(invoice:, paystack_mode:)
    end

    def paystack_mode
      # this should not be handled here
      # raise 'No Products for invoice' if products.empty?
      @paystack_mode ||= Paystack::PaymentModeService.call(products)
    end

    def paystack_client
      @paystack_client ||= ::Paystack::ClientService.call(account, account.payment_mode)
    end
  end
end
