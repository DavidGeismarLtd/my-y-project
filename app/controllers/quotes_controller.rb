class QuotesController < ApplicationController
  skip_before_action :verify_authenticity_token, only: :accept_quote
  include StripeSupport
  skip_before_action :authenticate_user!

  def new
    # @hide_header = true
    unless current_user
      store_user_location!
      redirect_to identify_user_path
    end
    @quote = Quote.new
    authorize @quote
  end

  def identify_user_path
    return new_organization_path({ checkout_type: 'quote' }) if current_tenant.has_enterprise_features

    new_user_registration_path({ checkout_type: 'quote' })
  end

  def create
    @quote = Quote.new(quote_params)
    authorize @quote
    @quote.user = current_user
    @quote.billable = determine_billable

    billing_detail = @quote.billable.billing_detail || @quote.billable.build_billing_detail
    billing_detail.assign_attributes(billing_detail_params)

    if @quote.valid? && billing_detail.valid?
      @quote.save
      billing_detail.save
      Stripe::CreateQuoteJob.perform_later(@quote.id)
      flash[:success] = I18n.t('flash.quotes.create.success')
      redirect_to quote_path(@quote), status: :see_other
    else
      @errors = @quote.errors.full_messages + billing_detail.errors.full_messages
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @quote = Quote.find(params[:id])
    authorize @quote
  end

  def determine_billable
    if current_user.respond_to?(:organization)
      current_user.organization
    else
      current_user
    end
  end

  def cancel_quote
    @quote = Quote.find(params[:id])
    stripe_quote = Stripe::Quote.cancel(
      @quote.stripe_quote_id,
      {},
      { api_key: stripe_account_api_key }
    )
    @quote.update(stripe_data: stripe_quote, status: stripe_quote.status)
    flash[:success] = 'Quote canceled successfully'
    redirect_to root_path
  end

  def accept_quote
    @quote = Quote.find(params[:id])
    Quotes::AcceptQuoteAndHandleInvoiceService.call(
      quote: @quote,
      stripe_account_api_key:
    )
    flash[:success] = I18n.t('flash.quotes.accept.success')
  rescue Stripe::StripeError => e
    Sentry.capture_exception(e)
    # Log the error for debugging purposes
    Rails.logger.error "Stripe error: #{e.message}"

    # Display a user-friendly error message
    flash[:error] = 'There was a problem processing your request. Please try again later.'
  ensure
    redirect_to quote_path(@quote)
  end

  def stripe_account_api_key
    @stripe_api_key ||= if @quote.account.demo?
                          @quote.account.global_config.test_stripe_account_api_key
                        else
                          @quote.account.global_config.live_stripe_account_api_key
                        end
  end

  def billing_detail_params
    params.require(:quote).permit(
      :company_name,
      :tax_number,
      :email,
      :line_1,
      :line_2,
      :city,
      :postal_code,
      :country,
      :phone
    )
  end

  def quote_params
    params
      .require(:quote)
      .permit(
        :phone,
        :email,
        :first_name,
        :last_name,
        :company_name,
        :tax_number,
        :line_1,
        :line_2,
        :city,
        :postal_code,
        :country,
        line_items_attributes: %i[id _destroy product_id quantity],
        line_items: %i[id _destroy product_id quantity]
      )
  end
end
