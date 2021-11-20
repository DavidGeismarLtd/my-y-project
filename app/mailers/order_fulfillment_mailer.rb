class OrderFulfillmentMailer < ApplicationMailer
  def confirm
    @invoice = params[:invoice]
    pdf = @invoice.pdf_record
    logger.info 'sending order confirmation email...'
    attachments[pdf.blob.filename.to_s] = { mime_type: pdf.blob.content_type, content: pdf.blob.download }
    mail(
      to: @invoice.user.email,
      subject: "Votre facture pour votre formation avec #{@invoice.account.name}"
    )
  end
end
