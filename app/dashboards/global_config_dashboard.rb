# frozen_string_literal: true

require 'administrate/base_dashboard'

class GlobalConfigDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    learning_api_key: Field::String,
    learning_company_id: Field::String,
    learning_sso_secret: Field::String,
    lms_base_url: Field::String,
    account_owner: Field::String,
    maintenance_mode: Field::Boolean,
    account_name: Field::String,
    default_locale: Field::Select.with_options(collection: %w[fr en]),
    account_subdomain: Field::String,
    maintenance_message: Field::Trix,
    backoffice_language: Field::Select.with_options(collection: %w[fr en]),
    google_analytics_measurement_id: Field::String,
    google_analytics_account_id: Field::String,
    program_index_seo_title: StringTranslatableField,
    program_index_meta_description: TextTranslatableField,
    program_index_og_title: StringTranslatableField,
    program_index_og_description: TextTranslatableField
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    lms_base_url
    account_owner
    account_name
    account_subdomain
    maintenance_mode
    backoffice_language
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    lms_base_url
    account_owner
    account_name
    account_subdomain
    maintenance_mode
    maintenance_message
    google_analytics_measurement_id
    google_analytics_account_id
    program_index_seo_title
    program_index_meta_description
    program_index_og_title
    program_index_og_description
    default_locale
    backoffice_language
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    learning_api_key
    learning_company_id
    lms_base_url
    learning_sso_secret
    maintenance_mode
    maintenance_message
    google_analytics_measurement_id
    google_analytics_account_id
    program_index_seo_title
    program_index_meta_description
    program_index_og_title
    program_index_og_description
    default_locale
    backoffice_language
  ].freeze

  # COLLECTION_FILTERS
  # a hash that defines filters that can be used while searching via the search
  # field of the dashboard.
  #
  # For example to add an option to search for open resources by typing "open:"
  # in the search field:
  #
  #   COLLECTION_FILTERS = {
  #     open: ->(resources) { resources.where(open: true) }
  #   }.freeze
  COLLECTION_FILTERS = {}.freeze

  # Overwrite this method to customize how authors are displayed
  # across all pages of the admin dashboard.
  #

  def display_resource(_resource)
    I18n.t('activerecord.models.global_config')
  end
end
