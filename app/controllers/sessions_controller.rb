class SessionsController < Devise::SessionsController

  def create

    self.resource = warden.authenticate!(auth_options)
    set_flash_message!(:notice, :signed_in)
    success = sign_in(resource_name, resource)
    yield resource if block_given?
    set_token(resource) if success
    respond_with resource, location: after_sign_in_path_for(resource)
  end

  def set_token
    hmac_secret = "mamacita"
    payload = {
        iat: DateTime.now.to_i,
        jti: resource.id,
        email: resource.email,
        firstName: resource.first_name,
        lastName: resource.last_name,
        phone: nil,
        lang: "fr",
        role: resource.admin ? "admin" : "learner",
        job: nil,
        organization: nil,
        keywords: nil
    }
    token = JWT.encode payload, hmac_secret, 'HS256'
    redirect_url =  request.base_url + after_sign_in_path_for(resource)
    # redirect = "https://zedental.360learning.com/?jwt=#{token}&route=#{redirect_url}"
  end
end
