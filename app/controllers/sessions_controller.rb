# frozen_string_literal: true

class SessionsController < Devise::SessionsController
  def new
    session[:sso] = request.referer == ENV['LMS_BASE_URL']
    super
  end

  def create
    self.resource = warden.authenticate!(auth_options)
    set_flash_message!(:notice, :signed_in)
    authentified = sign_in(resource_name, resource)
    yield resource if block_given?
    begin
      if authentified && session[:sso]
        redirect_url = sso_redirection_url(resource)
        session[:sso] = false
        redirect_to(redirect_url) && return
      end
    rescue SingleSignOn::UnauthorizedRessource => e
      puts e
    end
    respond_with resource, location: after_sign_in_path_for(resource)
  end

  def sso_redirection_url(resource)
    SingleSignOn::RedirectService.redirect_url(resource)
  end
end
