# frozen_string_literal: true

class DeviseUsers::RegistrationsController < Devise::RegistrationsController
  include DatalayerSupport
  include CatalogScoped
  before_action :configure_sign_up_params, only: [:create]
  before_action :check_signup_enabled, only: %i[new create]
  # before_action :configure_account_update_params, only: [:update]

  # GET /resource/sign_up
  def new
    super
  end

  # POST /resource    build_resource(sign_up_params)
  def create
    super
  end

  private

  def check_signup_enabled
    return if @catalog.allow_user_signup?

    flash[:error] = I18n.t('devise.registrations.alerts.sign_ups_not_enabled')
    redirect_to root_path
  end

  def configure_sign_up_params
    params[:user][:lms_email] = params[:user][:email]
    devise_parameter_sanitizer.permit(
      :sign_up,
      keys: permitted_attributes
    )
  end

  def permitted_attributes
    [
      :first_name,
      :last_name,
      :password,
      :email,
      :lms_email,
      :role,
      :company,
      :phone,
      :type,
      {
        custom_field_values_attributes: %i[
          value
          custom_field_definition_id
        ]
      }
    ]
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
