# # frozen_string_literal

class InvoiceBillingDetailForm
  # see https://guides.rubyonrails.org/active_model_basics.html#attribute-methods
  include ActiveModel::Model
  attr_accessor :invoice_params, :global_config, :to_full_name, :to_email, :to_phone, :to_tax_number, :to_line_1,
                :to_line_2, :to_city, :to_country, :to_postal_code, :to_company_name, :invoice_items_attributes, :invoice_items, :invoice, :billing_detail, :current_user, :current_billable, :is_company, :billable_kind, :to_contact_phone

  def initialize(invoice_params = {}, global_config, current_user, current_billable)
    self.current_user = current_user
    self.current_billable = current_billable
    self.invoice_params = invoice_params
    self.invoice = Invoice.new
    self.global_config = global_config
    self.invoice_items = invoice_params[:invoice_items_attributes] || []
  end

  def save
    ActiveRecord::Base.transaction do
      save_invoice!
      save_billing_details!
    end
    errors.empty?
  rescue StandardError => e
    if e.respond_to?(:record)
      e.record.errors.each do |error|
        errors.add(error.attribute, error.type)
      end
    end
    errors.empty?
  end

  private

  def save_invoice!
    @invoice = Invoice.new(invoice_params)
    @invoice.user = current_user
    @invoice.account = global_config.account
    @invoice.billable = current_billable
    @invoice.from_company_name = global_config.billing_details_company_name
    @invoice.from_company_number = global_config.billing_details_company_number
    @invoice.from_line_1 = global_config.billing_details_line_1
    @invoice.from_line_2 = global_config.billing_details_line_2
    @invoice.from_city = global_config.billing_details_city
    @invoice.from_postal_code = global_config.billing_details_zip_code
    @invoice.from_country = global_config.billing_details_country
    @invoice.from_email = global_config.billing_details_email
    @invoice.from_tax_number = global_config.billing_details_tax_number
    @invoice.account = global_config.account
    @invoice.compute_totals!
    @invoice.save!
  end

  def save_billing_details!
    @billing_detail = @invoice.billable.billing_detail || @invoice.billable.build_billing_detail
    @billing_detail.billable = @invoice.billable
    @billing_detail.account = @invoice.account
    @billing_detail.company_name = @invoice.to_company_name
    @billing_detail.tax_number = @invoice.to_tax_number
    @billing_detail.email = @invoice.to_email
    @billing_detail.line_1 = @invoice.to_line_1
    @billing_detail.line_2 = @invoice.to_line_2
    @billing_detail.city = @invoice.to_city
    @billing_detail.postal_code = @invoice.to_postal_code
    @billing_detail.country = @invoice.to_country
    @billing_detail.phone = @invoice.to_phone
    @billing_detail.first_name = @invoice.to_first_name
    @billing_detail.last_name = @invoice.to_last_name
    @billing_detail.contact_first_name = @invoice.to_contact_first_name
    @billing_detail.contact_last_name = @invoice.to_contact_last_name
    @billing_detail.contact_email = @invoice.to_contact_email
    @billing_detail.contact_phone = @invoice.to_contact_phone
    @billing_detail.billable_kind = @invoice.billable_kind
    @billing_detail.save!
  end
end
