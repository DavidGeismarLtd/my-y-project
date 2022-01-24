class OrderFulfillmentMailer < ApplicationMailer
  def confirm
    @invoice = params[:invoice]
    @user = @invoice.user
    pdf = @invoice.pdf_record
    logger.info 'sending order confirmation email...'
    attachments[pdf.blob.filename.to_s] = { mime_type: pdf.blob.content_type, content: pdf.blob.download }
    mail(
      to: customer_email,
      subject: "Votre facture pour votre formation avec #{@invoice.account.name}"
    )
  end

  def customer_email
    @invoice.user.guest ? @invoice.user.lms_email : @invoice.user.email
  end
end
