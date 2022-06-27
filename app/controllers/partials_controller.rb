class PartialsController < ApplicationController
  helper_method :future_sessions_with_available_seats, :product
  # no problem because only post / no get
  skip_before_action :verify_authenticity_token
  skip_before_action :authenticate_user!
  layout false

  def sessions_modal; end

  private

  def future_sessions_with_available_seats
    @future_sessions_with_available_seats ||= program.sessions_with_future_end_date.available_seats
  end

  def program
    @program ||= product.program
  end

  def product
    @product ||= Product.find(params[:product_id]).decorate
  end
end
