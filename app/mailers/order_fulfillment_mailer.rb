class OrderFulfillmentMailer < ApplicationMailer
  # TODO: make dynamic
  RECEIVER_EMAIL = 'contact@yunoo.io'.freeze
  default from: RECEIVER_EMAIL

  def confirm
    @invoice = params[:invoice]
    invoice_file_path = PdfCreationService.new(@invoice).perform
    attachments['invoice.pdf'] = File.read(invoice_file_path)
    logger.info 'sending order confirmation email...'
    mail(
      to: @invoice.user.email,
      subject: 'Votre commande a bien été traitée, voici votre confirmation'
    )
  end
end
