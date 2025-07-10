class InvoiceMailer < ApplicationMailer
  def send_invoice_from_quote
    @invoice = params[:invoice]
    @account = @invoice.account
    attachments[@invoice.pdf_record.blob.filename.to_s] =
      { mime_type: @invoice.pdf_record.blob.content_type, content: @invoice.pdf_record.blob.download }

    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: @account.account_mailer_from,
        to: @invoice.quote.email,
        subject: I18n.t(
          'mailers.invoice_mailer.send_invoice_from_quote.subject', account_name: @account.human_name
        )
      )
    end
  end

  def invoice_paid_by_customer
    @invoice = params[:invoice]
    @account = @invoice.account
    @customer = @invoice.billable
    attachments[@invoice.pdf_record.blob.filename.to_s] =
      { mime_type: @invoice.pdf_record.blob.content_type, content: @invoice.pdf_record.blob.download }
    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: @account.account_mailer_from,
        to: @customer.email,
        subject: I18n.t(
          'mailers.invoice_mailer.invoice_paid_by_customer.subject', account_name: @account.human_name
        )
      )
    end
  end

  def invoice_paid_by_organization
    @invoice = params[:invoice]
    @account = @invoice.account
    @organization = @invoice.billable
    attachments[@invoice.pdf_record.blob.filename.to_s] =
      { mime_type: @invoice.pdf_record.blob.content_type, content: @invoice.pdf_record.blob.download }
    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: @account.account_mailer_from,
        to: @organization.organization_owner.email,
        subject: I18n.t(
          'mailers.invoice_mailer.invoice_paid_by_organization.subject', account_name: @account.human_name
        )
      )
    end
  end
end
