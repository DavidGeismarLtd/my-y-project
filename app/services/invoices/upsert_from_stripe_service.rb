# generally speaking dont avoid setting the account for objects
# because things might fail in spec environments
module Invoices
  class UpsertFromStripeService < ApplicationService
    include StripeSupport
    attr_accessor :stripe_invoice, :livemode, :originator

    def initialize(stripe_invoice_id:, livemode:, originator: nil)
      self.livemode = livemode
      self.originator = originator
      self.stripe_invoice = fetch_stripe_invoice(stripe_invoice_id)
    end

    def call
      ActiveRecord::Base.transaction do
        ActsAsTenant.without_tenant do
          invoice = create_or_update_invoice!
          create_or_update_invoice_items!(invoice)
        end
      end
    end

    private

    def fetch_stripe_invoice(stripe_invoice_id)
      Stripe::Invoice.retrieve(
        stripe_invoice_id,
        stripe_headers(account: originator&.account, requested_mode: mode)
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
      invoice = Invoice.find_or_initialize_by(stripe_invoice_id: stripe_invoice['id'])
      invoice.assign_attributes(
        stripe_data: stripe_invoice,
        originator:,
        account_id: global_config&.account_id,
        billable: find_billable,
        currency: stripe_invoice['currency'],
        number: stripe_invoice['number'],
        status: stripe_invoice['status'],
        from_company_name: global_config&.billing_details_company_name,
        from_company_number: global_config&.billing_details_company_number,
        from_line_1: global_config&.billing_details_line_1,
        from_line_2: global_config&.billing_details_line_2,
        from_city: global_config&.billing_details_city,
        from_postal_code: global_config&.billing_details_zip_code,
        from_country: global_config&.billing_details_country,
        from_email: global_config&.billing_details_email,
        from_tax_number: global_config&.billing_details_tax_number,
        to_email: stripe_invoice['customer_email'],
        to_full_name: stripe_invoice['customer_name'],
        total_without_tax_cents: stripe_invoice['subtotal_excluding_tax'],
        total_with_tax_cents: stripe_invoice['total'],
        total_tax_cents: stripe_invoice['tax'] || 0,
        total_discount_cents: stripe_invoice['total_discount_amounts'].sum { |d| d['amount'] }
      )
      if stripe_invoice['customer_address']
        invoice.assign_attributes(
          to_city: stripe_invoice['customer_address']['city'],
          to_country: stripe_invoice['customer_address']['country'],
          to_line_1: stripe_invoice['customer_address']['line1'],
          to_line_2: stripe_invoice['customer_address']['line2'],
          to_postal_code: stripe_invoice['customer_address']['postal_code']
        )
      end
      invoice.user_id = originator&.user_id
      invoice.save!
      attach_pdf_from_stripe(invoice)
      invoice
    end

    def global_config
      @global_config ||= originator&.account&.global_config
    end

    def create_or_update_invoice_items!(invoice)
      stripe_invoice['lines']['data'].each do |line_item|
        invoice_item = invoice.line_items.find_or_initialize_by(product_id: product_for_line_item(line_item['price']['product']).id)
        invoice_item.assign_attributes(
          description: line_item['description'],
          quantity: line_item['quantity'],
          total_without_tax_cents: line_item['amount_excluding_tax'],
          currency: line_item['currency'],
          account_id: global_config&.account_id
        )
        invoice_item.save!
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
            "No billable object found for #{mode} stripe customer id: #{stripe_invoice['customer']} "
    end
  end
end
