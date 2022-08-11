class PdfCreationService < ApplicationService
  attr_accessor :invoice

  def initialize(invoice)
    self.invoice = invoice
    super()
  end

  def call
    save_pdf_locally
    attach_pdf_to_invoice
  end

  protected

  def attach_pdf_to_invoice
    invoice.pdf_record.attach(
      io: File.open(invoice_local_path),
      filename: "#{invoice.number}.pdf"
    )
  end

  def save_pdf_locally
    File.open(invoice_local_path, 'wb') do |file|
      file << pdf
    end
  end

  def invoice_local_path
    @invoice_local_path ||= "/tmp/invoice-#{invoice.number}.pdf"
  end

  def pdf
    @pdf ||= ActionController::Base.new.render_to_string(
      pdf_params
    )
  end

  def pdf_params
    {
      pdf: "Invoice No. #{invoice.number}",
      page_size: 'A4',
      template: 'invoices/show.html.erb',
      layout: 'pdf.html',
      orientation: 'Portrait',
      lowquality: true,
      formats: :html,
      encoding: 'utf8',
      zoom: 1,
      dpi: 75,
      locals: {
        invoice: invoice
      }
    }
  end
end
