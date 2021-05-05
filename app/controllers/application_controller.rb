# frozen_string_literal: true

# application controller
class ApplicationController < ActionController::Base
  set_current_tenant_through_filter
  before_action :set_current_tenant_by_subdomain_and_domain, unless: -> { request.domain == ENV['PLATFORM_DOMAIN'] }
  before_action :set_global_editables, unless: -> { request.domain == ENV['PLATFORM_DOMAIN'] }
  before_action :store_user_location!, if: :storable_location?
  before_action :authenticate_user!
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  # def masquerade!
  #   binding.pry
  #   return if params[Devise.masquerade_param.to_s].blank?
  #
  #   klass = if params[:masqueraded_resource_class].blank?
  #             if Devise.masqueraded_resource_class
  #               Devise.masqueraded_resource_class
  #             elsif defined?(User)
  #               User
  #             end
  #           else
  #             params[:masqueraded_resource_class].constantize
  #           end
  #   return unless klass
  #
  #   resource = GlobalID::Locator.locate_signed params[Devise.masquerade_param], for: 'masquerade'
  #
  #   masquerade_sign_in(resource) if resource
  # end

  def after_sign_in_path_for(resource)
    if resource.is_a?(Administrator)
      stored_location_for(resource) || '/admin'
    else
      super
    end
  end

  def set_current_tenant_by_subdomain_and_domain
    current_account = Account.find_by(
      domain: request.domain,
      subdomain: subdomain
    )
    set_current_tenant(current_account)
  end

  def subdomain
    request.subdomain.present? ? request.subdomain : nil
  end

  # Its important that the location is NOT stored if:
  # - The request method is not GET (non idempotent)
  # - The request is handled by a Devise controller such as Devise::SessionsController as that could cause an
  #    infinite redirect loop.
  # - The request is an Ajax request as this can lead to very unexpected behaviour.
  def storable_location?
    request.get? && is_navigational_format? && !devise_controller? && !request.xhr?
  end

  def set_global_editables
    return if @global_editables

    global_editables = Page.find_by(name: 'all')
                           .editable_fields
                           .where.not(kind: %w[background_image image])

    @global_editables = EditableFieldsCollection.new(
      value: global_editables
    )
  end

  def app_host
    port = Rails.env.development? ? ':3000' : nil
    "#{current_tenant.subdomain}.#{current_tenant.domain}#{port}"
  end

  def store_user_location!
    # :user is the scope we are authenticating
    store_location_for(:user, request.fullpath)
  end
end
