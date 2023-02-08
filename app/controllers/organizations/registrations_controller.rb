module Organizations
  class RegistrationsController < ApplicationController
    include ModalSupport
    skip_for_modal_methods(%i[registrations_for_user registrations_for_learning_item])

    def registrations_for_user
      authorize organization
      @user = User.find(params[:user_id])
      @registrations = Registration.where(
        user_id: @user.id,
        organization_id: params[:organization_id]
      )
      render layout: 'remote_modal', locals: { modal_title: I18n.t('organizations.enrolled_in_learning_item.title') }
    end

    def registrations_for_learning_item
      authorize organization
      @learning_item ||= GlobalID::Locator.locate(params[:learning_item_global_id])
      @registrations = Registration.where(learning_item: @learning_item, organization: params[:organization_id])
      render_modal
    end

    def organization
      @organization ||= Organization.includes(
        users: :registrations
      ).find(params[:id] || params[:organization_id])
    end
  end
end
