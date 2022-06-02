class PartialsController < ApplicationController
  helper_method :future_sessions_with_available_seats, :product, :collaborators, :product, :learning_item, :organization
  # no problem because only post / no get
  skip_before_action :verify_authenticity_token
  skip_before_action :authenticate_user!
  layout false

  def sessions_modal; end

  def collaborators
    @collaborators ||= organization
                       .collaborators
                       .without_registrations
                       .or(
                         organization
                           .collaborators
                           .without_registration_to_learning_item(learning_item)
                       ).distinct
  end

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
