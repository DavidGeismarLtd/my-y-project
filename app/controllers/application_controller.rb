# frozen_string_literal: true

class ApplicationController < ActionController::Base
  include Pundit
  before_action :store_user_location!, if: :storable_location?
  before_action :authenticate_user!
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def user_not_authorized
    flash[:error] = "Vous n'êtes pas authorisé a accéder à cette page"
    redirect_to(request.referrer || root_path)
  end

  def after_sign_in_path_for(resource)
    stored_location_for(resource) || root_path
  end

  # Its important that the location is NOT stored if:
  # - The request method is not GET (non idempotent)
  # - The request is handled by a Devise controller such as Devise::SessionsController as that could cause an 
  #    infinite redirect loop.
  # - The request is an Ajax request as this can lead to very unexpected behaviour.
  def storable_location?
    request.get? && is_navigational_format? && !devise_controller? && !request.xhr? 
  end

  def store_user_location!
    # :user is the scope we are authenticating
    store_location_for(:user, request.fullpath)
  end
end
