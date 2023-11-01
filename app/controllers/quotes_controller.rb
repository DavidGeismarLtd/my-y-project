class QuotesController < ApplicationController
  skip_before_action :verify_authenticity_token, only: :accept_quote
  include StripeSupport
  skip_before_action :authenticate_user!
  def new
    @quote = Quote.new
  end

  def accept_quote
    @quote = Quote.find(params[:id])
    binding.pry
    stripe_quote = Stripe::Quote.accept(
      @quote.stripe_quote_id,
      {},
      stripe_headers(account: @quote.account, requested_mode: 'test')
    )
    @quote.update(stripe_data: stripe_quote.to_json, status: :accepted)
    flash[:success] = 'Quote accepted successfully'
    redirect_to root_path
  end

  def create
    @quote = Quote.new(quote_params)
    if @quote.save
      Stripe::CreateQuoteService.call(quote: @quote)
      flash[:success] = 'Quote created successfully'
      redirect_to root_path
    else
      render :new
    end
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
        line_items_attributes: %i[id _destroy product_id quantity]
      )
  end
end
