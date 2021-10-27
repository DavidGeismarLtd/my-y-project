class OrderFulfillmentMailer < ApplicationMailer
  # TODO: make dynamic
  RECEIVER_EMAIL = 'contact@yunoo.io'.freeze
  default from: RECEIVER_EMAIL

  def confirm
    @invoice = params[:invoice]
    attachments['invoice.pdf'] = WickedPdf.new.pdf_from_string(
      render_to_string(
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
    )
    logger.info 'sending order confirmation email...'
    mail(
      to: @invoice.user.email,
      subject: 'Votre commande a bien été traitée, voici votre confirmation'
    )
  end
end
