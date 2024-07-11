# ONLY FOR DEBUGGING INVOICE DESIGN
class InvoicesController < ApplicationController
  include StripeSupport
  include IdentifyUserSupport

  def new
    # @hide_header = true
    @invoice_billing_detail_form = InvoiceBillingDetailForm.new({}, current_tenant.global_config, current_user,
                                                                current_billable)
  end

  def create
    global_config = current_tenant.global_config
    @invoice_billing_detail_form = InvoiceBillingDetailForm.new(invoice_params, global_config, current_user,
                                                                current_billable)

    if @invoice_billing_detail_form.save
      generate_invoice
      flash[:success] = I18n.t('flash.invoices.create.success')
      redirect_to invoice_path(@invoice_billing_detail_form.invoice.id), status: :see_other
    else
      flash[:error] = @invoice_billing_detail_form.errors.full_messages.join(', ')
      redirect_to new_invoice_path
    end
  end

  def show
    @invoice = Invoice.find(params[:id])
  end

  private

  def generate_invoice
    "#{current_tenant.invoicing_service.classify}::CreateInvoiceJob".constantize.perform_later(@invoice_billing_detail_form.invoice.id)
  end

  def checkout_type
    'direct'
  end

  def checkout_mode
    'invoice'
  end

  def billing_details_params; end

  def invoice_params
    params.require(:invoice_billing_detail_form).permit(
      :to_full_name,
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
      :to_contact_email,
      :billable_kind,
      :is_company,
      invoice_items_attributes: %i[id _destroy product_id quantity],
      invoice_items: %i[id _destroy product_id quantity]
    )
  end
end
