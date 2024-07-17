class QuotesController < ApplicationController
  include StripeSupport

  def new
    @quote = Quote.new
    authorize @quote
    @billing_detail = current_billable.billing_detail
  end

  # we need to find a way to reinject the billing details with errors into the invoice form
  # in case of failures
  def create
    @quote = Quote.new(quote_params)
    authorize @quote
    @quote.user = current_user
    @quote.billable = current_billable
    @quote.compute_totals!

    if @quote.save
      generate_quote
      redirect_to quote_path(@quote), success: I18n.t('flash.quotes.create.success')
    else
      @billing_detail = current_billable.billing_detail
      render :new
    end
  end

  def generate_quote
    Stripe::CreateQuoteJob.perform_now(@quote.id)
  end

  def show
    @quote = Quote.find(params[:id])
    authorize @quote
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
