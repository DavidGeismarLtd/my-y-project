class InvoiceMailer < ApplicationMailer
  def send_invoice_from_quote
    @invoice = params[:invoice]
    @account = @invoice.account
    attachments[@invoice.pdf_record.blob.filename.to_s] =
      { mime_type: @invoice.pdf_record.blob.content_type, content: @invoice.pdf_record.blob.download }
    mail(
      from: @account.account_mailer_from,
      to: @invoice.quote.email,
      subject: I18n.t(
        'mailers.invoice_mailer.send_invoice_from_quote.subject', account_name: @account.human_name
      )
    )
  end
end
