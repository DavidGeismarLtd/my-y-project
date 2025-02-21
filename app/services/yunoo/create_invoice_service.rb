# creates the pdf to attach to the invoice
module Yunoo
  class CreateInvoiceService < ApplicationService
    attr_accessor :invoice, :account

    def initialize(invoice)
      self.invoice = invoice
      self.account = invoice.account
      super()
    end

    def call
      local_file = PdfCreationService.call(invoice.number, 'invoices/yunoo_invoice', invoice:)
      invoice.pdf_record.attach(
        io: File.open(local_file),
        filename: "#{invoice.number}.pdf"
      )
      broadcast_invoice(invoice)
    end

    def broadcast_invoice(invoice)
      Turbo::StreamsChannel.broadcast_replace_to(
        "invoice_#{invoice.id}",
        target: "invoice_details_#{invoice.id}",
        partial: 'invoices/details',
        locals: { invoice:, account: }
      )
    end
  end
end
