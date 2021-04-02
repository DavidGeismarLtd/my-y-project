# frozen_string_literal: true

class ApplicationController < ActionController::Base
  set_current_tenant_through_filter
  before_action :set_current_tenant_by_subdomain_and_domain
  before_action :store_user_location!, if: :storable_location?
  before_action :authenticate_user!
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  def after_sign_in_path_for(resource)
    if resource.is_a?(Administrator)
      stored_location_for(resource) || '/admin'
    else
      super
    end
  end

  def set_current_tenant_by_subdomain_and_domain
    current_account = if request.domain != ENV['APP_DOMAIN']
                        Account.find_by(
                          domain: request.domain,
                          subdomain: request.subdomain
                        )
                      else
                        Account.find_by(subdomain: request.subdomain)
                      end
    set_current_tenant(current_account)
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
