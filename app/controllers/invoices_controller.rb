# ONLY FOR DEBUGGING INVOICE DESIGN
class InvoicesController < ApplicationController
  include IdentifyUserSupport
  before_action :set_invoice, only: %i[show edit update destroy]
  before_action :set_billable, only: %i[new create edit update]

  def new
    @invoice = Invoice.new
    @billable = current_billable
    @billing_detail = @billable.billing_detail
  end

  def create
    @invoice = Invoice.new(invoice_params)
    @invoice.billable = @billable
    @invoice.user = current_user
    copy_billing_details_to_invoice
    @invoice.compute_totals!
    if @invoice.save
      generate_invoice
      redirect_to @invoice, success: I18n.t('flash.invoices.create.success')
    else
      @billing_detail = @billable.billing_detail
      render :new
    end
  end

  def show
    @invoice = Invoice.find(params[:id])
  end

  private

  def generate_invoice
    "#{current_tenant.invoicing_service.classify}::CreateInvoiceJob".constantize.perform_later(@invoice.id)
  end

  def checkout_type
    'direct'
  end

  def checkout_mode
    'invoice'
  end

  def set_invoice
    @invoice = Invoice.find(params[:id])
  end

  def set_billable
    @billable = current_billable
  end

  def copy_billing_details_to_invoice
    billing_detail = @billable.billing_detail
    return unless billing_detail

    @invoice.to_city = billing_detail.city
    @invoice.to_company_name = billing_detail.company_name
    @invoice.to_contact_email = billing_detail.contact_email
    @invoice.to_contact_first_name = billing_detail.contact_first_name
    @invoice.to_contact_last_name = billing_detail.contact_last_name
    @invoice.to_contact_phone = billing_detail.contact_phone
    @invoice.to_country = billing_detail.country
    @invoice.to_email = billing_detail.email
    @invoice.to_first_name = billing_detail.first_name
    @invoice.to_last_name = billing_detail.last_name
    @invoice.to_line_1 = billing_detail.line_1
    @invoice.to_line_2 = billing_detail.line_2
    @invoice.to_phone = billing_detail.phone
    @invoice.to_postal_code = billing_detail.postal_code
    @invoice.to_tax_number = billing_detail.tax_number
  end

  def invoice_params
    params.require(:invoice).permit(
      :to_full_name,
      :to_first_name,
      :to_last_name,
      :to_email,
      :to_phone,
      :to_tax_number,
      :to_line_1,
      :to_line_2,
      :to_city,
      :to_country,
      :to_postal_code,
      :to_company_name,
      :to_contact_first_name,
      :to_contact_last_name,
      :to_contact_phone,
      :to_contact_email,
      :billable_kind,
      :is_company,
      invoice_items_attributes: %i[id _destroy product_id quantity],
      invoice_items: %i[id _destroy product_id quantity],
      billing_detail_attributes: %i[
        id billable_kind billable_type city company_name company_number
        contact_email contact_first_name contact_last_name contact_phone country
        current_increment email first_name invoice_prefix last_name line_1
        line_2 name phone postal_code send_invoice_after_checkout tax_number
      ]
    )
  end
end
