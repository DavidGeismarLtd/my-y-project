# frozen_string_literal: true

# application controller
class ApplicationController < ActionController::Base
  include PunditRescue
  include Pundit::Authorization
  include TenantSetter
  # should be after TenantSetter !!
  include CatalogScoped
  include ShopIdentification
  include LocaleHandler
  include DomainIdentification
  include RedirectHelper
  include MaglevSiteSupport
  include BillableHelper

  # around_action :global_request_logging
  before_action :set_variant_based_on_account
  before_action :reset_direct_checkout_session
  before_action :redirect_to_maintenance_path_if_maintenance_mode?, except: [:maintenance]
  before_action :set_currency
  before_action :set_datalayer_actions
  before_action :set_global_editables, unless: :maglev_site_enabled?
  before_action :store_user_location!, if: :storable_location?
  before_action :authenticate_user!, except: %i[switch_locale switch_currency], unless: :within_maglev_engine?
  helper_method :skills, :languages, :categories, :entities
  helper_method :enterprise_features_available

  def after_sign_in_path_for(resource)
    return products_path if session['user_return_to']&.include?('/robots')

    redirection_path = stored_location_for(resource)

    Rails.logger.info "After sign in path for #{resource.email} is #{redirection_path}"

    if resource.manager? || resource.account_owner?
      redirection_path || '/admin'
    elsif resource.organization_owner?
      if redirection_path == '/organizations/new' || redirection_path.nil?
        root_path
      else
        redirection_path
      end
    elsif resource.collaborator?
      nil
    else
      Rails.logger.info "User #{resource.email} is not a manager, organization owner or collaborator"
      redirection_path || root_path
    end
  end

  def switch_currency
    session["tenant_#{current_tenant.id}_currency"] = if current_tenant.currency_codes.include?(params[:currency])
                                                        params[:currency]
                                                      else
                                                        current_tenant.default_currency.code
                                                      end
    redirect_to url_with_selected_locale(
      params[:current_path],
      params[:locale] || current_tenant.default_language.code
    )
  end

  def switch_locale
    redirect_to url_with_selected_locale(
      params[:current_path],
      params[:locale] || current_tenant.default_locale
    )
  end

  def store_user_location!(params = nil)
    # :user is the scope we are authenticating
    url = request.fullpath
    url += "?#{params.to_query}" if params
    store_location_for(:user, url)
  end

  # Its important that the location is NOT stored if:
  # - The request method is not GET (non idempotent)
  # - The request is handled by a Devise controller such as Devise::SessionsController as that could cause an
  #    infinite redirect loop.
  # - The request is an Ajax request as this can lead to very unexpected behaviour.
  def storable_location?
    request.get? &&
      is_navigational_format? &&
      location_storable_page &&
      !request.xhr?
  end

  def location_storable_page
    !devise_controller? && !organizations_controller? && !select_account_page?
  end

  def select_account_page?
    request.path.include?('select-account')
  end

  def organizations_controller?
    is_a?(OrganizationsController)
  end

  def set_global_editables
    return if @global_editables

    cache_key = ::Cache::Service.instance.build_cache_key(current_tenant.id, 'pages', 'all')
    global_editables = ::Cache::Service.instance.fetch cache_key, expires_in: 12.hours do
      Page.find_by(name: 'all')
          .editable_fields
          .includes([:text_translations])
          .where
          .not(
            kind: %w[
              background_image
              image
            ]
          ).to_a
    end
    @global_editables = EditableFieldsCollection.new(
      value: global_editables
    )
  end

  protected

  def global_request_logging
    logger.info "USERAGENT: #{request.headers['HTTP_USER_AGENT']}"
    logger.info "REMOTE IP: #{request.remote_ip}, IP : #{request.ip}"
    begin
      yield
    ensure
      logger.info "response_status: #{response.status}"
    end
  end

  def set_currency
    return unless session["tenant_#{current_tenant.id}_currency"].blank?

    session["tenant_#{current_tenant.id}_currency"] = ActsAsTenant.current_tenant.default_currency_code
  end

  def enterprise_features_available
    @enterprise_features_available ||= current_tenant.has_enterprise_features
  end

  def entities
    cache_key = ::Cache::Service.instance.build_cache_key(current_tenant.id, ['entities'])
    @entities ||= ::Cache::Service.instance.fetch(cache_key, expires_in: 12.hours) do
      Entity.with_published_products_in_catalog(@catalog)
    end
  end

  def skills
    cache_key = ::Cache::Service.instance.build_cache_key(current_tenant.id, ['skills'])
    @skills ||= ::Cache::Service.instance.fetch(cache_key, expires_in: 12.hours) do
      Skill.includes(:string_translations).visible_in_published_products
    end
  end

  def categories
    cache_key = ::Cache::Service.instance.build_cache_key(current_tenant.id, ['categories'])
    @categories ||= ::Cache::Service.instance.fetch(cache_key, expires_in: 12.hours) do
      Category.includes(:string_translations).in_published_products
    end
  end

  def languages
    cache_key = ::Cache::Service.instance.build_cache_key(current_tenant.id, ['languages'])
    @languages ||= ::Cache::Service.instance.fetch(cache_key, expires_in: 12.hours) do
      Language.in_published_products(I18n.locale)
    end
  end

  def redirect_to_maintenance_path_if_maintenance_mode?
    return redirect_to maintenance_path if should_redirect_to_maintenance_path?
  end

  def should_redirect_to_maintenance_path?
    !%w[sessions maintenances].include?(controller_name) && !current_user&.admin? && current_tenant.maintenance_mode
  end

  def query_arr(options = {})
    arr = []
    options.each do |key, val|
      arr << [key, val]
    end
    arr
  end

  def reset_direct_checkout_session
    session["direct_checkout_#{current_tenant.id}"] = nil
  end

  def set_datalayer_actions
    session[:datalayer_actions] ||= []
  end

  def set_variant_based_on_account
    account = current_tenant
    return unless account
    variant_name = account.variant

    request.variant = variant_name.to_sym
    # Rails will use the default `show.html.erb` if the variant template does not exist
  end

  def default_sorting_attribute
    :updated_at
  end

  def default_sorting_direction
    :desc
  end

  attr_reader :current_account
end
