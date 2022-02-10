class OrderFulfillmentMailer < ApplicationMailer
  include MailerHelper
  def confirm
    @invoice = params[:invoice]
    @user = @invoice.user
    pdf = @invoice.pdf_record
    attachments[pdf.blob.filename.to_s] = { mime_type: pdf.blob.content_type, content: pdf.blob.download }
    mail(
      from: account_mailer_from(@user.account),
      to: customer_email,
      subject: I18n.t('mailers.invoice.subject', account_name: @invoice.account.human_name)
    )
  end

  def customer_email
    @invoice.user.guest ? @invoice.user.lms_email : @invoice.user.email
  end
end
