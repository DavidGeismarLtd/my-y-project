class PdfCreationService
  def initialize(invoice)
    @invoice = invoice
  end

  def perform
    pdf = ActionController::Base.new.render_to_string(
      pdf: "Invoice No. #{@invoice.id}",
      page_size: 'A4',
      template: 'invoices/show.html.erb',
      layout: 'pdf.html',
      orientation: 'Landscape',
      lowquality: true,
      formats: :html,
      encoding: 'utf8',
      zoom: 1,
      dpi: 75,
      locals: {
        invoice: @invoice
      }
    )
    invoice_local_path = "/tmp/invoice-#{@invoice.id}.pdf"

    File.open(invoice_local_path, 'wb') do |file|
      file << pdf
    end

    invoice_local_path
  end
end
