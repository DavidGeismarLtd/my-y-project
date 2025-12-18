# frozen_string_literal: true

require 'administrate/base_dashboard'

class CatalogDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    id: Field::Number,
    name: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.catalog_mode_multi? }
    ),
    title: Field::Mobility::String,
    subtitle: Field::Mobility::Text,
    slug: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.catalog_mode_multi? }
    ),
    is_default: Field::Boolean.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.catalog_mode_multi? }
    ),
    allow_user_signin: Field::Boolean,
    allow_user_signup: Field::Boolean,
    catalogs_products: Field::HasMany.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.catalog_mode_multi? }
    ),
    access_type: ImprovedSelectField.with_options(
      collection: Catalog.present_access_types
    ),
    products: Field::HasMany.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.catalog_mode_multi? },
      scope: -> { Product.published_in_any_locale }
    ),
    public_url: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.catalog_mode_multi? }
    )
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    is_default
    name
    public_url
    products
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    name
    is_default
    title
    subtitle
    public_url
    allow_user_signin
    allow_user_signup
    catalogs_products
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    name
    is_default
    title
    subtitle
    access_type
    allow_user_signin
    allow_user_signup
    products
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
  def display_resource(catalog)
    catalog.name
  end
end
