class QuoteMailer < ApplicationMailer
  def send_quote
    @quote = params[:quote]
    @account = @quote.account
    attachments[@quote.pdf_record.blob.filename.to_s] =
      { mime_type: @quote.pdf_record.blob.content_type, content: @quote.pdf_record.blob.download }
    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: @account.account_mailer_from,
        to: @quote.to_deliverable_email,
        subject: I18n.t(
          'mailers.quote_mailer.send_quote.subject', account_name: @account.human_name
        )
      )
    end
  end
end
