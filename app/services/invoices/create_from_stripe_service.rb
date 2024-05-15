module Invoices
  class CreateFromStripeService < ApplicationService
    include StripeSupport
    attr_accessor :stripe_invoice, :livemode, :originator

    def initialize(stripe_invoice_id:, originator:, livemode:)
      self.livemode = livemode
      self.originator = originator
      self.stripe_invoice = fetch_stripe_invoice(stripe_invoice_id)
      super()
    end

    def call
      ActiveRecord::Base.transaction do
        ActsAsTenant.without_tenant do
          return unless originator

          invoice = create_or_update_invoice!
          create_invoice_items!(invoice)
        end
      end
    end

    private

    def fetch_stripe_invoice(stripe_invoice_id)
      Stripe::Invoice.retrieve(
        stripe_invoice_id,
        stripe_headers(account:, requested_mode: mode)
      )
    end

    def attach_pdf_from_stripe(invoice)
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

    def create_or_update_invoice!
      Invoice.find_or_create_by!(stripe_invoice_id: stripe_invoice['id']) do |invoice|
        invoice.stripe_data = stripe_invoice
        invoice.originator = originator
        invoice.account_id = global_config.account_id
        invoice.billable = find_billable
        invoice.currency = stripe_invoice['currency']
        invoice.number = stripe_invoice['number']
        invoice.status = stripe_invoice['status']
        invoice.from_company_name = global_config.billing_details_company_name
        invoice.from_company_number = global_config.billing_details_company_number
        invoice.from_line_1 = global_config.billing_details_line_1
        invoice.from_line_2 = global_config.billing_details_line_2
        invoice.from_city = global_config.billing_details_city
        invoice.from_postal_code = global_config.billing_details_zip_code
        invoice.from_country = global_config.billing_details_country
        invoice.from_email = global_config.billing_details_email
        invoice.from_tax_number = global_config.billing_details_tax_number
        invoice.to_email = stripe_invoice['customer_email']
        invoice.to_full_name = stripe_invoice['customer_name']
        if stripe_invoice['customer_address']
          invoice.to_city = stripe_invoice['customer_address']['city']
          invoice.to_country = stripe_invoice['customer_address']['country']
          invoice.to_line_1 = stripe_invoice['customer_address']['line1']
          invoice.to_line_2 = stripe_invoice['customer_address']['line2']
          invoice.to_postal_code = stripe_invoice['customer_address']['postal_code']
        end
        invoice.total_without_tax_cents = stripe_invoice['subtotal_excluding_tax']
        invoice.total_with_tax_cents = stripe_invoice['total']
        invoice.total_tax_cents = stripe_invoice['tax'] || 0
        invoice.total_discount_cents = stripe_invoice['total_discount_amounts'].sum { |d| d['amount'] }
        invoice.user_id = originator.user_id
        invoice.save!
        attach_pdf_from_stripe(invoice)
        invoice
      end
    end

    def global_config
      @global_config ||= originator.account.global_config
    end

    def account
      @account ||= originator.account
    end

    def create_invoice_items!(invoice)
      stripe_invoice['lines']['data'].each do |line_item|
        invoice.invoice_items.create!(
          product_id: product_for_line_item(line_item['price']['product']).id,
          description: line_item['description'],
          quantity: line_item['quantity'],
          total_without_tax_cents: line_item['amount_excluding_tax'],
          # vat_rate: calculate_vat_rate(line_item['tax_amounts']),
          currency: line_item['currency']
        )
      end
    end

    def product_for_line_item(stripe_product_id)
      product = Product.find_by("stripe_#{mode}_product_id": stripe_product_id)

      return product if product

      raise ActiveRecord::RecordNotFound, "No product found for stripe product id: #{stripe_product_id}"
    end

    def mode
      @mode ||= livemode ? 'live' : 'test'
    end

    def find_billable
      return @billable if @billable

      @billable = User.find_by("stripe_#{mode}_customer_id": stripe_invoice['customer']) || Organization.find_by("stripe_#{mode}_customer_id": stripe_invoice['customer'])

      return @billable if @billable

      raise ActiveRecord::RecordNotFound,
            "No billable object found for stripe customer id: #{stripe_invoice['customer']}"
    end
  end
end
