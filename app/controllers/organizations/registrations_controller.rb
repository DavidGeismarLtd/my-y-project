module Organizations
  class RegistrationsController < ApplicationController
    layout false
    include ModalSupport
    skip_for_modal_methods(%i[registrations_for_user registrations_for_learning_item])

    def registrations_for_user
      authorize organization
      @user = User.find(params[:user_id])
      @registrations = Registration.where(
        user_id: @user.id,
        organization_id: params[:organization_id]
      )
    end

    def registrations_for_learning_item
      authorize organization
      @learning_item ||= GlobalID::Locator.locate(params[:learning_item_global_id])
      @registrations = Registration.where(learning_item: @learning_item, organization_id: params[:organization_id])
    end

    def registrations_for_product
      authorize organization
      @product ||= Product.find(params[:product_id])
      @registrations = Registration.where(product: @product, organization_id: params[:organization_id])
    end

    private

    def organization
      @organization ||= Organization.find(params[:organization_id])
    end
  end
end
