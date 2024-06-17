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

  def new_order_fulfilled
    @payment_transaction = params[:payment_transaction]
    @account = @payment_transaction.account
    @user = params[:user]
    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: 'noreply@yunoo.io',
        to: @account.email_delivery,
        subject: I18n.t('mailers.order_fulfillment.new_order_fulfilled.subject', account_name: @account.human_name)
      )
    end
  end
end
