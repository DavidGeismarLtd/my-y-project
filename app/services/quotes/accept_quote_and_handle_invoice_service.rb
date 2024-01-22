module Quotes
  class AcceptQuoteAndHandleInvoiceService < ApplicationService
    attr_accessor :quote, :stripe_account_api_key, :global_config

    def initialize(quote:, stripe_account_api_key:)
      self.quote = quote
      self.stripe_account_api_key = stripe_account_api_key
      self.global_config = quote.account.global_config
      super()
    end

    def call
      ActiveRecord::Base.transaction do
        @stripe_quote = accept_stripe_quote
        update_quote_record
        stripe_invoice = create_and_finalize_invoice
        invoice = build_invoice_record(stripe_invoice)
        invoice.save!
        attach_pdf_from_stripe(stripe_invoice, invoice)
        InvoiceMailer.with(invoice:).send_invoice_from_quote.deliver_later
        invoice
      end
    end

    private

    def accept_stripe_quote
      Stripe::Quote.accept(
        quote.stripe_quote_id,
        {},
        { api_key: stripe_account_api_key }
      )
    end

    def update_quote_record
      quote.update!(stripe_data: @stripe_quote, status: :accepted)
    end

    def create_and_finalize_invoice
      stripe_invoice = update_stripe_invoice
      finalize_stripe_invoice(stripe_invoice)
    end

    def build_invoice_record(stripe_invoice)
      Invoice.new(
        user_id: quote.user_id,
        stripe_data: stripe_invoice.to_json, # Assuming you want to store the raw Stripe invoice data
        stripe_invoice_id: stripe_invoice.id,
        quote_id: quote.id,
        status: stripe_invoice.status,
        account_id: quote.account_id,
        currency: stripe_invoice.currency,
        to_email: stripe_invoice.customer_email,
        total_with_tax_cents: stripe_invoice.total,
        total_without_tax_cents: stripe_invoice.subtotal, # Assuming subtotal is total without tax
        total_tax_cents: stripe_invoice.tax || 0,
        total_discount_cents: stripe_invoice.discount || 0,
        total_with_tax_and_discount_cents: stripe_invoice.total,
        from_company_name: global_config.billing_details_company_name,
        from_company_number: global_config.billing_details_company_number,
        from_line_1: global_config.billing_details_line_1,
        from_line_2: global_config.billing_details_line_2,
        from_city: global_config.billing_details_city,
        from_postal_code: global_config.billing_details_zip_code,
        from_country: global_config.billing_details_country,
        from_email: global_config.billing_details_email,
        from_tax_number: global_config.billing_details_tax_number,
        to_city: quote.city,
        to_country: quote.country,
        to_full_name: quote.customer_full_name,
        to_line_1: quote.line_1,
        to_line_2: quote.line_2,
        to_phone: quote.phone_number,
        to_postal_code: quote.postal_code,
        to_tax_number: quote.tax_number,
        billable: quote.billable
      )
    end

    def attach_pdf_from_stripe(stripe_invoice, invoice)
      pdf_url = stripe_invoice.invoice_pdf

      begin
        file = Tempfile.new(['stripe_invoice', '.pdf'])
        file.binmode # Ensure the file is in binary mode for PDFs
        file.write(URI.open(pdf_url).read)
        file.rewind

        invoice.pdf_record.attach(
          io: File.open(file.path),
          filename: "stripe_invoice_#{stripe_invoice.id}.pdf",
          content_type: 'application/pdf'
        )
      rescue OpenURI::HTTPError => e
        Rails.logger.error "There was an error downloading the PDF: #{e.message}"
        # Handle the error as needed
      ensure
        file.close
        file.unlink # Deletes the Tempfile
      end
    end

    def update_stripe_invoice
      Stripe::Invoice.update(
        @stripe_quote.invoice,
        invoice_update_params,
        { api_key: stripe_account_api_key }
      )
    end

    def finalize_stripe_invoice(stripe_invoice)
      Stripe::Invoice.finalize_invoice(
        stripe_invoice.id,
        {},
        { api_key: stripe_account_api_key }
      )
    end

    def invoice_update_params
      {
        auto_advance: true,
        collection_method: 'send_invoice',
        metadata: JSON.parse(@stripe_quote.metadata.to_s),
        days_until_due: 30
      }
    end
  end
end
