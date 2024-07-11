module Yunoo
  class CreateInvoiceJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(invoice_id)
      invoice = ::Invoice.find(invoice_id)
      ::Yunoo::CreateInvoiceService.call(
        invoice
      )
    end
  end
end
