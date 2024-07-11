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
    end
  end
end
