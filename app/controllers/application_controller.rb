# frozen_string_literal: true

# application controller
class ApplicationController < ActionController::Base
  include Pundit
  include TenantSetter
  include ShopIdentification
  include DomainIdentification
  include LocaleHandler
  before_action :set_featured_skills
  before_action :set_global_editables
  before_action :store_user_location!, if: :storable_location?
  before_action :authenticate_user!

  def after_sign_in_path_for(resource)
    if resource.super_admin?
      stored_location_for(resource) || super_admin_accounts_path
    elsif resource.manager? || resource.account_owner?
      stored_location_for(resource) || '/admin'
    else
      super
    end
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

  def set_featured_skills
    @featured_skills = Skill.most_used(20, current_tenant)
  end
end
