class QuotesController < ApplicationController
  skip_before_action :authenticate_user!
  def new
    @quote = Quote.new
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
