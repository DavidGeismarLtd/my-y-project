class QuotesController < ApplicationController
  skip_before_action :verify_authenticity_token, only: :accept_quote
  include StripeSupport
  skip_before_action :authenticate_user!, only: %i[new create]
  def new
    unless current_user
      store_user_location!
      redirect_to identify_user_path
    end
    @quote = Quote.new
    authorize @quote
  end

  def identify_user_path
    return select_account_path({ checkout_type: 'quote' }) if current_tenant.has_enterprise_features

    new_user_registration_path({ checkout_type: 'quote' })
  end

  def create
    @quote = Quote.new(quote_params)
    @quote.user = current_user
    @quote.billable = determine_billable

    billing_detail = @quote.billable.billing_detail || @quote.billable.build_billing_detail
    billing_detail.assign_attributes(billing_detail_params)

    if @quote.valid? && billing_detail.valid?
      @quote.save
      billing_detail.save
      Stripe::CreateQuoteService.call(quote: @quote)
      flash[:success] = 'Quote created successfully'
      redirect_to root_path
    else
      flash.now[:error] = @quote.errors.full_messages + billing_detail.errors.full_messages
      render :new
    end
  end

  def determine_billable
    current_user.organization || current_user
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
    @account = @quote.account
    stripe_quote = Stripe::Quote.accept(
      @quote.stripe_quote_id,
      {},
      { api_key: stripe_account_api_key }
      # stripe_headers(account: @quote.account, requested_mode: 'test')
    )
    @quote.update(stripe_data: stripe_quote, status: :accepted)
    stripe_invoice = Stripe::Invoice.update(
      stripe_quote.invoice,
      { auto_advance: true, collection_method: 'send_invoice', metadata: JSON.parse(stripe_quote.metadata.to_s),
        days_until_due: 30 },
      { api_key: stripe_account_api_key }
      # stripe_headers(account: @quote.account, requested_mode: 'test')
    )
    @invoice = Invoice.new(
      user_id: @quote.user_id,
      stripe_data: stripe_invoice,
      stripe_invoice_id: stripe_invoice.id,
      quote_id: @quote.id,
      status: stripe_invoice.status,
      account_id: @quote.account_id,
      currency: stripe_invoice.currency,
      to_email: stripe_invoice.customer_email,
      total_with_tax_cents: stripe_invoice.total,
      total_without_tax_cents: stripe_invoice.total_excluding_tax,
      total_tax_cents: stripe_invoice.tax || 0,
      total_discount_cents: stripe_invoice.discount || 0,
      total_with_tax_and_discount_cents: stripe_invoice.total,
      from_company_name: @account.billing_detail.company_name,
      from_company_number: @account.billing_detail.company_number,
      from_line_1: @account.billing_detail.line_1,
      from_line_2: @account.billing_detail.line_2,
      from_city: @account.billing_detail.city,
      from_postal_code: @account.billing_detail.postal_code,
      from_country: @account.billing_detail.country,
      from_email: @account.billing_detail.email,
      from_tax_number: @account.billing_detail.tax_number,
      to_city: @quote.city,
      to_country: @quote.country,
      to_email: @quote.email,
      to_full_name: @quote.customer_full_name,
      to_line_1: @quote.line_1,
      to_line_2: @quote.line_2,
      to_phone: @quote.phone_number,
      to_postal_code: @quote.postal_code,
      to_tax_number: @quote.tax_number
    )
    @invoice.billable = @quote.billable
    @invoice.save!
    # attach invoice
    stripe_invoice = Stripe::Invoice.finalize_invoice(
      stripe_invoice.id,
      {},
      stripe_headers(account: @quote.account, requested_mode: 'test')
    )

    @invoice.update(stripe_data: stripe_invoice, status: stripe_invoice.status)
    attach_pdf_from_stripe(stripe_invoice)
    flash[:success] = 'Quote accepted successfully'
    # redirect back
    redirect_back(fallback_location: root_path)
    # redirect_to root_path
  end

  def attach_pdf_from_stripe(stripe_invoice)
    # Assuming `stripe_invoice.invoice_pdf` returns the URL of the PDF
    pdf_url = stripe_invoice.invoice_pdf

    # Create the blob and attach it to the invoice
    downloaded_pdf = URI.open(pdf_url)
    @invoice.pdf_record.attach(io: downloaded_pdf, filename: "stripe_invoice_#{stripe_invoice.id}.pdf",
                               content_type: 'application/pdf')

    # Close the file
    downloaded_pdf.close
  rescue OpenURI::HTTPError => e
    Rails.logger.error "There was an error downloading the PDF: #{e.message}"
  end

  def total_excluding_tax_from_stripe(stripe_invoice)
    stripe_invoice.lines.data.map(&:amount_excluding_tax).reduce(:+)
  end

  def build_metadata(_quote); end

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
      :country
    )
  end

  def quote_params
    params
      .require(:quote)
      .permit(
        :phone_number,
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
        line_items_attributes: %i[id _destroy product_id quantity]
      )
  end
end
