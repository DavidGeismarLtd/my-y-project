# frozen_string_literal: true

class SessionsController < Devise::SessionsController
  def create
    self.resource = warden.authenticate!(auth_options)
    set_flash_message!(:notice, :signed_in)
    authentified = sign_in(resource_name, resource)
    yield resource if block_given?
    begin
      redirect_to(sso_redirection_url(resource)) && return if authentified
    rescue SingleSignOn::UnprocessableRessource => e
      puts e
    end
    respond_with resource, location: after_sign_in_path_for(resource)
  end

  def sso_redirection_url(resource)
    SingleSignOn::RedirectService.redirect_url(resource, params[:user][:origin])
  end
end
