# frozen_string_literal: true

# application controller
class ApplicationController < ActionController::Base
  include PunditRescue
  include Pundit
  include TenantSetter
  include ShopIdentification
  include LocaleHandler
  include DomainIdentification
  include RedirectHelper

  around_action :global_request_logging
  before_action :check_admin_mode
  before_action :set_datalayer_actions
  before_action :set_global_editables
  before_action :store_user_location!, if: :storable_location?
  before_action :masquerade!
  before_action :authenticate_user!, except: :switch_locale
  before_action :set_skills, :set_languages
  helper :masquerades_url

  def after_sign_in_path_for(resource)
    if resource.manager? || resource.account_owner?
      stored_location_for(resource) || '/admin'
    else
      super
    end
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
      !devise_controller? &&
      !request.xhr?
  end

  def set_global_editables
    return if @global_editables

    global_editables = Page.find_by(name: 'all')
                           .editable_fields
                           .includes([:text_translations])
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

  def transfer_guest_to_user
    return if current_user.admin?

    current_user.lms_email = guest_user.lms_email if guest_user.lms_email
    guest_user.registrations.update_all(user_id: current_user.id)
    guest_user.tickets.update_all(user_id: current_user.id)
    guest_user.payment_transactions.update_all(user_id: current_user.id)
    guest_user.invoices.update_all(user_id: current_user.id)
    current_user.save!
  end

  def set_currency
    ActsAsTenant.current_tenant&.shops&.first&.currency
  end

  # https://stackoverflow.com/questions/25283493/multiple-inner-joins-with-polymorphic-association
  def set_skills
    @skills = Skill
              .preload(
                :string_translations,
                learning_items_skills: { learning_item: :products }
              )
              .joins(
                'JOIN learning_items_skills ON learning_items_skills.skill_id = skills.id JOIN products ON products.learning_item_id = learning_items_skills.learning_item_id'
              )
              .where(
                learning_items_skills: { visible: true },
                products: { publication_status: 'published' }
              )
              .uniq
  end

  def set_languages
    @languages = Product.published_available_languages_cached(current_tenant)
  end

  def check_admin_mode
    if !%w[sessions maintenances].include?(controller_name) && !current_user&.admin? && current_tenant.maintenance_mode
      redirect_to under_maintenance_path
    end
  end

  def query_arr(options = {})
    arr = []
    options.each do |key, val|
      arr << [key, val]
    end
    arr
  end

  def set_datalayer_actions
    session[:datalayer_actions] ||= []
  end
end
