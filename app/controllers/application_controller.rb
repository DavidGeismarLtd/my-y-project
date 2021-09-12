# frozen_string_literal: true

# application controller
class ApplicationController < ActionController::Base
  set_current_tenant_through_filter
  before_action :set_current_tenant_by_subdomain_and_domain, unless: -> { base_app(request) }
  before_action :set_featured_skills, unless: -> { base_app(request) }
  around_action :set_locale
  before_action :set_global_editables, unless: -> { base_app(request) }
  before_action :store_user_location!, if: :storable_location?
  before_action :authenticate_user!
  include Pundit

  def after_sign_in_path_for(resource)
    if resource.super_admin?
      super_admin_accounts_path
    elsif resource.manager? || resource.account_owner?
      '/admin'
    else
      super
    end
  end

  def current_shop
    current_tenant&.shops&.first
  end

  def base_app(request)
    platform_subdomain?(request) &&
      platform_domain?(request)
  end

  def platform_domain?(request)
    if Rails.env.development?
      request.domain == ENV['PLATFORM_DOMAIN'] ||
        request.domain == 'ngrok.io'
    else
      request.domain == ENV['PLATFORM_DOMAIN']
    end
  end

  def platform_subdomain?(request)
    if Rails.env.development?
      request.subdomain.blank? ||
        request.subdomain == 'yunoo.eu'
    else
      ENV['PLATFORM_SUBDOMAINS']
        .split(',')
        .include?(request.subdomain)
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
    request.get? &&
      is_navigational_format? &&
      !devise_controller? &&
      !request.xhr?
  end

  def set_global_editables
    return if @global_editables

    global_editables = Page.find_by(name: 'all')
                           .editable_fields
                           .where
                           .not(
                             kind: %w[
                               background_image
                               image
                             ]
                           )

    @global_editables = EditableFieldsCollection.new(
      value: global_editables
    )
  end

  def set_locale(&action)
    locale = if base_app(request)
               extract_locale_from_accept_language_header
             else
               current_shop&.locale || extract_locale_from_accept_language_header
             end
    I18n.with_locale(
      locale,
      &action
    )
  end

  def extract_locale_from_accept_language_header
    accept_language = request.env['HTTP_ACCEPT_LANGUAGE']
    return unless accept_language

    accept_language = accept_language.scan(/^[a-z]{2}/).first
    return accept_language if %w[fr en].include?(accept_language)

    'fr'
  end

  def set_featured_skills
    @featured_skills = Skill.most_used(20, current_tenant)
  end

  def store_user_location!(params = nil)
    # :user is the scope we are authenticating
    url = request.fullpath
    url += "?#{params.to_query}" if params
    store_location_for(:user, url)
  end
end
