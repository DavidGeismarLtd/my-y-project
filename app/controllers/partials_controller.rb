class PartialsController < ApplicationController
  helper_method :future_sessions_with_available_seats, :product, :learning_item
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

  def learning_item
    @learning_item ||= GlobalID::Locator.locate(params[:learning_item_global_id])
  end

  def organization
    @organization ||= Organization.find(params[:organization_id])
  end

  def product
    @product ||= Product.find(params[:product_id]).decorate
  end
end
