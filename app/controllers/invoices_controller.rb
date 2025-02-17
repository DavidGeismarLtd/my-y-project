# ONLY FOR DEBUGGING INVOICE DESIGN
class InvoicesController < ApplicationController
  include IdentifyUserSupport
  before_action :set_invoice, only: %i[show edit update destroy]

  def new
    if params[:product_id].present?
      @product = Product.find(params[:product_id])
      if @product
        @invoice = Invoice.new
        authorize @invoice
        @billing_detail = current_billable.billing_detail
      else
        flash[:error] = 'You must select a product to create an invoice'
        redirect_back(fallback_location: root_path)
      end
    else
      flash[:error] = 'You must select a product to create an invoice'
      redirect_back(fallback_location: root_path)
    end
  end

  # we need to find a way to reinject the billing details with errors into the invoice form
  # in case of failures
  def create
    @invoice = Invoice.new(invoice_params)
    # authorize @invoice
    set_invoice_details

    if @invoice.save
      generate_invoice
      redirect_to @invoice
    else
      @product = Product.find(params[:product_id])
      @billing_detail = current_billable.billing_detail
      render :new
    end
  end

  def show
    @invoice = Invoice.find(params[:id])
  end

  private

  def set_invoice_details
    global_config = current_tenant.global_config
    @invoice.user = current_user
    @invoice.billable = current_billable
    @invoice.from_company_name = global_config&.billing_details_company_name
    @invoice.from_company_number = global_config&.billing_details_company_number
    @invoice.from_line_1 = global_config&.billing_details_line_1
    @invoice.from_line_2 = global_config&.billing_details_line_2
    @invoice.from_city = global_config&.billing_details_city
    @invoice.from_postal_code = global_config&.billing_details_zip_code
    @invoice.from_country = global_config&.billing_details_country
    @invoice.from_email = global_config&.billing_details_email
    @invoice.from_tax_number = global_config&.billing_details_tax_number
    @invoice.compute_totals!
  end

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
      :purchase_order_number,
      line_items_attributes: %i[id _destroy product_id quantity],
      line_items: %i[id _destroy product_id quantity]
    )
  end
end
