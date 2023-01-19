class OrderFulfillmentMailer < ApplicationMailer
  def confirm
    @invoice = params[:invoice]
    @user = @invoice.user
    @account = @user.account
    pdf = @invoice.pdf_record
    attachments[pdf.blob.filename.to_s] = { mime_type: pdf.blob.content_type, content: pdf.blob.download }
    mail(
      from: @account.account_mailer_from,
      to: @invoice.user.email,
      subject: I18n.t('mailers.invoice.subject', account_name: @invoice.account.human_name)
    )
  end
end
