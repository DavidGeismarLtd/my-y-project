class PartialsController < ApplicationController
  helper_method :future_sessions_with_available_seats, :product, :collaborators, :product, :learning_item,
                :organization, :product_credit_counts
  # no problem because only post / no get
  skip_before_action :verify_authenticity_token
  skip_before_action :authenticate_user!
  layout false

  def sessions_modal; end

  def enroll_collaborator_to_learning_items_modal
    @collaborator = Collaborator.find(params[:collaborator_id])
    @valid_credits = organization.valid_credits
  end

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

  def product_credit_counts
    @product_credit_counts ||= Product
                               .includes(:organization_credits)
                               .published_in_current_locale
                               .each_with_object({}) do |product, hash|
      hash[product] = product
                      .organization_credits
                      .where(
                        organization_id: organization.id,
                        status: 'valid'
                      ).count
    end
  end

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
