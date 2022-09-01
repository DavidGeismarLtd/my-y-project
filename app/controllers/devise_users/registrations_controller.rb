# frozen_string_literal: true

class DeviseUsers::RegistrationsController < Devise::RegistrationsController
  include DatalayerSupport
  helper_method :editables
  before_action :configure_sign_up_params, only: [:create]
  # before_action :configure_account_update_params, only: [:update]

  # GET /resource/sign_up
  def new
    @organization_form = OrganizationForm.new if current_tenant.has_enterprise_features
    super
  end

  # POST /resource    build_resource(sign_up_params)
  def create
    super
  end

  # GET /resource/edit
  # def edit
  #   super
  # end

  # PUT /resource
  # def update
  #   super
  # end

  # DELETE /resource
  # def destroy
  #   super
  # end

  # GET /resource/cancel
  # Forces the session data which is usually expired after sign
  # in to be expired now. This is useful if the user wants to
  # cancel oauth signing in/up in the middle of the process,
  # removing all OAuth session data.
  # def cancel
  #   super
  # end

  # protected

  # If you have extra params to permit, append them to the sanitizer.
  def configure_sign_up_params
    params[:user][:lms_email] = params[:user][:email]
    devise_parameter_sanitizer.permit(
      :sign_up,
      keys: %i[
        first_name
        last_name
        password
        email
        lms_email
        role
        company
        phone
        type
      ]
    )
  end

  def editables
    @editables ||=
      EditableFieldsCollection.new(
        value: editable_fields
      )
  end

  def editable_fields
    @editable_fields ||= page
                         .editable_fields
                         .where.not(kind: %w[background_image image])
  end

  def page
    @page ||= Page.find_by(name: 'organization_new')
  end

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_account_update_params
  #   devise_parameter_sanitizer.permit(:account_update, keys: [:attribute])
  # end
  # The path used after sign up for inactive accounts.
  # def after_inactive_sign_up_path_for(resource)
  #   super(resource)
  # end
end
