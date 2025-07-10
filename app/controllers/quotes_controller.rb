class QuotesController < ApplicationController
  include IdentifyUserSupport
  skip_before_action :verify_authenticity_token, only: %i[accept_quote cancel_quote]

  def new
    if params[:product_id].present?
      @product = Product.find(params[:product_id])
      if @product
        @quote = Quote.new
        authorize @quote
        @billing_detail = current_billable.billing_detail
      else
        flash[:error] = 'You must select a product to create a quote'
        redirect_back(fallback_location: root_path)
      end
    else
      flash[:error] = 'You must select a product to create a quote'
      redirect_back(fallback_location: root_path)
    end
  end

  # we need to find a way to reinject the billing details with errors into the invoice form
  # in case of failures
  def create
    @quote = Quote.new(quote_params)
    authorize @quote
    set_quote_details

    if @quote.save
      generate_quote
      redirect_to quote_path(@quote), success: I18n.t('flash.quotes.create.success')
    else
      @product = Product.find(params[:quote][:product_id])
      @billing_detail = current_billable.billing_detail
      render :new
    end
  end

  def show
    @quote = Quote.find(params[:id])
    authorize @quote
  end

  def cancel_quote
    @quote = Quote.find(params[:id])
    @quote.update(canceled_at: Time.zone.now)
    authorize @quote
    Quotes::Stripe::CancelQuoteService.call(quote: @quote, stripe_account_api_key:)
    redirect_to quote_path(@quote), success: I18n.t('flash.quotes.cancel.success')
  end

  def accept_quote
    @quote = Quote.find(params[:id])
    @quote.accepted_at = Time.zone.now
    @quote.purchase_order_number = params[:quote][:purchase_order_number] if params[:quote].present?
    @quote.save!
    Quotes::AcceptQuoteAndHandleInvoiceService.call(
      quote: @quote,
      stripe_account_api_key:
    )
    @quote.reload
    redirect_to invoice_path(I18n.locale, @quote.invoice), success: I18n.t('flash.quotes.accept.success')
  rescue Stripe::StripeError => e
    Sentry.capture_exception(e)
    # Log the error for debugging purposes
    Rails.logger.error "Stripe error: #{e.message}"

    # Display a user-friendly error message
    flash[:error] = 'There was a problem processing your request. Please try again later.'
    redirect_to quote_path(@quote)
  end

  def stripe_account_api_key
    @stripe_api_key ||= if @quote.account.demo?
                          @quote.account.global_config.test_stripe_account_api_key
                        else
                          @quote.account.global_config.live_stripe_account_api_key
                        end
  end

  private

  def checkout_type
    'direct'
  end

  def checkout_mode
    'quote'
  end

  def set_quote_details
    global_config = current_tenant.global_config
    @quote.user = current_user
    @quote.billable = current_billable
    @quote.from_company_name = global_config&.billing_details_company_name
    @quote.from_company_number = global_config&.billing_details_company_number
    @quote.from_line_1 = global_config&.billing_details_line_1
    @quote.from_line_2 = global_config&.billing_details_line_2
    @quote.from_city = global_config&.billing_details_city
    @quote.from_postal_code = global_config&.billing_details_zip_code
    @quote.from_country = global_config&.billing_details_country
    @quote.from_email = global_config&.billing_details_email
    @quote.from_tax_number = global_config&.billing_details_tax_number
    @quote.currency = Currency.find_by(code: session["tenant_#{current_tenant.id}_currency"])&.code || current_tenant.default_currency.code
    @quote.compute_totals!
  end

  def generate_quote
    Stripe::CreateQuoteJob.perform_later(@quote.id)
  end

  def quote_params
    params
      .require(:quote)
      .permit(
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
        line_items_attributes: %i[id _destroy product_id quantity],
        line_items: %i[id _destroy product_id quantity]
      )
  end
end
