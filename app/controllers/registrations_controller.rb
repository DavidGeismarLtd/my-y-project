class RegistrationsController < ApplicationController

  def index_as_modal
    @learning_item ||= GlobalID::Locator.locate(params[:learning_item_global_id])
    @registrations = Registration.where(learning_item: @learning_item, organization: params[:organization_id])
    render 'organizations/collaborators/enrolled_in_learning_item', layout: false
  end
end