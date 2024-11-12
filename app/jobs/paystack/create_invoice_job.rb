module Paystack
  class CreateInvoiceJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(invoice_id)
      invoice = ::Invoice.find(invoice_id)
      ::Paystack::CreateInvoiceService.call(invoice:)
    end
  end
end

# ActiveRecord::Base.transaction do
#   stripe_invoice = Stripe::Invoices::CreateFromInvoice.call(
#     invoice: @invoice
#   )
#   @invoice.stripe_invoice_id = stripe_invoice.id
#   @invoice.stripe_data = stripe_invoice
#   @invoice.save!
# end
