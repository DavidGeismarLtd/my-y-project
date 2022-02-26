# frozen_string_literal: true

require 'administrate/base_dashboard'

class ProductDashboard < Administrate::BaseDashboard
  include MoneyRails::ActionViewExtension
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    # cannot be made searchable ...
    item: Field::Polymorphic.with_options(
      classes: [Program, Session, Group],
      order: "lms_data->'name' ASC".arel_sql,
      scope: { session: -> { Session.includes([:program]).future_end_date } }
    ),
    item_type: Field::String,
    price: PriceField.with_options(
      searchable: false
    ),
    publication_status: ImprovedSelectField.with_options(
      collection: Product.present_publication_status_select
    ),
    deprecated: Field::Boolean,
    user_deactivation_period_in_days: Field::Number,
    created_at: Field::DateTime,
    updated_at: Field::DateTime
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    item
    item_type
    price
    publication_status
    user_deactivation_period_in_days
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    item
    item_type
    price
    publication_status
    user_deactivation_period_in_days
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    item
    price
    publication_status
    user_deactivation_period_in_days
  ].freeze

  # COLLECTION_FILTERS
  # a hash that defines filters that can be used while searching via the search
  # field of the dashboard.
  #
  # For example to add an option to search for open resources by typing "open:"
  # in the search field:
  COLLECTION_FILTERS = {
    for_sale: ->(resources) { resources.where(deprecated: false) },
    deprecated: ->(resources) { resources.where(deprecated: true) }
  }.freeze
  COLLECTION_FILTERS = {}.freeze

  # Overwrite this method to customize how products are displayed
  # across all pages of the admin dashboard.
  #
  def display_resource(product)
    "#{product.item.yunoo_title} (#{humanized_money_with_symbol(product.price)})"
  end
end
