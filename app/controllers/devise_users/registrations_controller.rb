# frozen_string_literal: true

class DeviseUsers::RegistrationsController < Devise::RegistrationsController
  include TrackingHelper
  before_action :configure_sign_up_params, only: [:create]
  after_action :set_datalayer, only: :create
  after_action :current_or_guest_user, only: :create
  # before_action :configure_account_update_params, only: [:update]

  # GET /resource/sign_up
  def new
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
      ]
    )
  end

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_account_update_params
  #   devise_parameter_sanitizer.permit(:account_update, keys: [:attribute])
  # end

  # The path used after sign up.
  def after_sign_up_path_for(_resource)
    url_with_param(super, 'sign_up', 'success')
  end

  def set_datalayer
    @datalayer.push({
                      event: 'sign_up',
                      user_id: current_user.id
                    })
  end

  # The path used after sign up for inactive accounts.
  # def after_inactive_sign_up_path_for(resource)
  #   super(resource)
  # end
end
