# ONLY FOR DEBUGGING INVOICE DESIGN
class InvoicesController < ApplicationController
  include IdentifyUserSupport
  before_action :set_invoice, only: %i[show edit update destroy]

  def new
    @invoice = Invoice.new
    authorize @invoice
    @billing_detail = current_billable.billing_detail
  end

  # we need to find a way to reinject the billing details with errors into the invoice form
  # in case of failures
  def create
    @invoice = Invoice.new(invoice_params)
    @invoice.user = current_user
    @invoice.billable = current_billable
    @invoice.compute_totals!

    if @invoice.save
      generate_invoice
      redirect_to @invoice, success: I18n.t('flash.invoices.create.success')
    else
      binding.pry
      @billing_detail = current_billable.billing_detail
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

  def invoice_params
    params.require(:invoice).permit(
      :billable_kind,
      :to_country,
      :to_first_name,
      :to_last_name,
      :to_email,
      :to_phone,
      :to_line_1,
      :to_line_2,
      :to_city,
      :to_postal_code,
      :to_country,
      :to_company_name,
      :to_tax_number,
      :to_contact_first_name,
      :to_contact_last_name,
      :to_contact_email,
      :to_contact_phone,
      invoice_items_attributes: %i[id _destroy product_id quantity],
      invoice_items: %i[id _destroy product_id quantity]
    )
  end
end
