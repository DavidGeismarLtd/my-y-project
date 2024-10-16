# generally speaking dont avoid setting the account for objects
# because things might fail in spec environments
module Invoices
  class UpsertFromPaystackService < ApplicationService
    attr_accessor :paystack_invoice, :livemode, :originator

    def initialize(paystack_invoice_id:, livemode:, originator: nil)
      self.livemode = livemode
      self.originator = originator
      self.paystack_invoice = fetch_paystack_invoice(paystack_invoice_id)
    end

    def call
      ActiveRecord::Base.transaction do
        ActsAsTenant.without_tenant do
          invoice = create_or_update_invoice!
          # create_or_update_invoice_items!(invoice)
        end
      end
    end

    private

    def fetch_paystack_invoice(paystack_invoice_id)
      paystack_client.retrieve_payment_request(
        paystack_invoice_id
      )
    end

    def attach_pdf_from_paystack(invoice)
      pdf_url = paystack_invoice.pdf_url

      begin
        file = Tempfile.new(['paystack_invoice', '.pdf'])
        file.binmode # Ensure the file is in binary mode for PDFs
        file.write(URI.open(pdf_url).read)
        file.rewind

        invoice.pdf_record.attach(
          io: File.open(file.path),
          filename: "paystack_invoice_#{paystack_invoice.id}.pdf",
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
      invoice = Invoice.find_or_initialize_by(paystack_invoice_id: paystack_invoice.id)
      invoice.assign_attributes(
        paystack_data: paystack_invoice,
        originator:,
        account_id: global_config&.account_id,
        billable: find_billable,
        currency: paystack_invoice.currency,
        number: paystack_invoice.invoice_number,
        status: paystack_invoice.status,
        from_company_name: global_config&.billing_details_company_name,
        from_company_number: global_config&.billing_details_company_number,
        from_line_1: global_config&.billing_details_line_1,
        from_line_2: global_config&.billing_details_line_2,
        from_city: global_config&.billing_details_city,
        from_postal_code: global_config&.billing_details_zip_code,
        from_country: global_config&.billing_details_country,
        from_email: global_config&.billing_details_email,
        from_tax_number: global_config&.billing_details_tax_number,
        to_email: paystack_invoice.customer['email'],
        to_full_name: paystack_invoice.customer['first_name'] + ' ' + paystack_invoice.customer['last_name'],
        total_without_tax_cents: paystack_invoice.amount,
        total_with_tax_cents: paystack_invoice.amount,
        total_tax_cents: 0,
        total_discount_cents: paystack_invoice.discount || 0
      )
      if paystack_invoice_address
        invoice.assign_attributes(
          to_city: paystack_invoice_address['city'],
          to_country: paystack_invoice_address['country'],
          to_line_1: paystack_invoice_address['line1'],
          to_line_2: paystack_invoice_address['line2'],
          to_postal_code: paystack_invoice_address['postal_code']
        )
      end
      invoice.user_id = originator&.user_id
      invoice.save!
      if paystack_invoice.pdf_url
        attach_pdf_from_paystack(invoice)
      else
        ::Yunoo::CreateInvoiceService.call(invoice)
      end
      invoice
    end

    def paystack_invoice_address
      @paystack_invoice_address ||= paystack_invoice.customer['metadata']['address']
    end

    def global_config
      @global_config ||= originator&.account&.global_config
    end

    def account
      @account ||= global_config&.account
    end

    # def create_or_update_invoice_items!(invoice)
    #   paystack_invoice.line_items.each do |line_item|
    #     invoice_item = invoice.line_items.find_or_initialize_by(product_id: product_for_line_item(line_item['price']['product']).id)
    #     invoice_item.assign_attributes(
    #       description: line_item['name'],
    #       quantity: line_item['quantity'],
    #       total_without_tax_cents: line_item['amount'],
    #       currency: paystack_invoice.currency,
    #       account_id: global_config&.account_id
    #     )
    #     invoice_item.save!
    #   end
    # end

    def product_for_line_item(paystack_product_id)
      product = Product.find_by("paystack_#{mode}_product_id": paystack_product_id)

      return product if product

      raise ActiveRecord::RecordNotFound, "No product found for paystack product id: #{paystack_product_id}"
    end

    def mode
      @mode ||= livemode ? 'live' : 'test'
    end

    def paystack_client
      @paystack_client ||= ::Paystack::ClientService.call(account, mode)
    end

    def find_billable
      return @billable if @billable

      @billable = User.find_by("paystack_#{mode}_customer_id": paystack_invoice.customer['id']) || Organization.find_by("paystack_#{mode}_customer_id": paystack_invoice.customer['id'])

      return @billable if @billable

      raise ActiveRecord::RecordNotFound,
            "No billable object found for #{mode} paystack customer id: #{paystack_invoice.customer['id']} "
    end
  end
end
