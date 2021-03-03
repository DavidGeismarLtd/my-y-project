# frozen_string_literal: true

class DeviseUsers::InvitationsController < Devise::InvitationsController
  before_action :configure_update_params, only: [:update]
  def update
    raw_invitation_token = update_resource_params[:invitation_token]
    self.resource = accept_resource
    invitation_accepted = resource.errors.empty?

    yield resource if block_given?

    if invitation_accepted
      if params[:accepted_legal_notice_at] != '1'
        flash[:error] = 'Vous devez accepter les mentions légales pour créer un compte'
        respond_with_navigational(resource) { render :edit }
      else
        resource.legal_notice_acceptances.create
      end
      if resource.class.allow_insecure_sign_in_after_accept
        flash_message = resource.active_for_authentication? ? :updated : :updated_not_active
        set_flash_message :notice, flash_message if is_flashing_format?
        resource.after_database_authentication
        sign_in(resource_name, resource)
        respond_with resource, location: after_accept_path_for(resource)
      else
        set_flash_message :notice, :updated_not_active if is_flashing_format?
        respond_with resource, location: new_session_path(resource_name)
      end
    else
      resource.invitation_token = raw_invitation_token
      respond_with_navigational(resource) { render :edit }
    end
  end

  protected

  def configure_update_params
    now = Time.current
    params[:user][:accepted_newsletter_at] = now if params[:user][:accepted_newsletter_at] == '1'
    devise_parameter_sanitizer.permit(
      :accept_invitation,
      keys: %i[first_name last_name password password_confirmation
               accepted_newsletter_at accepted_legal_notice_at invitation_token]
    )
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
  # def configure_sign_up_params
  #   now = Time.current
  #   params[:user][:accepted_newsletter_at] = now if params[:user][:accepted_newsletter_at] == '1'
  #   devise_parameter_sanitizer.permit(:sign_up,
  #                                     keys: %i[first_name last_name password email password_confirmation
  #                                              accepted_newsletter_at accepted_legal_notice_at])
  # end

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_account_update_params
  #   devise_parameter_sanitizer.permit(:account_update, keys: [:attribute])
  # end

  # The path used after sign up.
  # def after_sign_up_path_for(resource)
  #   super(resource)
  # end

  # The path used after sign up for inactive accounts.
  # def after_inactive_sign_up_path_for(resource)
  #   super(resource)
  # end
end
