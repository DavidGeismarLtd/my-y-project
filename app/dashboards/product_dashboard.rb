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
    learning_item: Field::Polymorphic.with_options(
      classes: [Program, Session, Group],
      order: "lms_data->'name' ASC".arel_sql,
      scope: { session: -> { Session.includes([:program]).future_end_date } }
    ),
    stripe_product_id: Field::String,
    stripe_price_id: Field::String,
    learning_item_type: Field::String,
    price: PriceField.with_options(
      searchable: false
    ),
    argument_ids: MultipleSelectField.with_options(
      searchable: false,
      display: :description
    ),
    recommended_products: Field::HasMany.with_options(
      scope: -> { Product.publication_status_published }
    ),
    stripe_checkout_mode: ImprovedSelectField.with_options(
      collection: Product.present_stripe_checkout_modes_select
    ),
    only_show_in_available_languages: Field::Boolean,
    meta_description: TextTranslatableField.with_options(searchable: false),
    headline: StringTranslatableField.with_options(searchable: false),
    description: TrixTranslatableField.with_options(searchable: false),
    short_description: StringTranslatableField.with_options(searchable: false),
    best_seller_tag: Field::Boolean,
    goals: TrixTranslatableField,
    og_title: StringTranslatableField.with_options(searchable: false),
    og_description: TextTranslatableField.with_options(searchable: false),
    seo_title: StringTranslatableField.with_options(searchable: false),
    languages: Field::HasMany,
    header_video: StringTranslatableField.with_options(searchable: false),
    yunoo_title: StringTranslatableField.with_options(searchable: false),
    publication_status: ImprovedSelectField.with_options(
      collection: Product.present_publication_status_select
    ),
    price_recurring_interval_count: Field::Number,
    price_recurring_interval: ImprovedSelectField.with_options(
      collection: Product.present_price_recurring_interval
    ),
    deprecated: Field::Boolean,
    order: Field::Number,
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
    yunoo_title
    order
    learning_item
    learning_item_type
    stripe_checkout_mode
    price
    publication_status
    user_deactivation_period_in_days
    only_show_in_available_languages
    stripe_product_id
    stripe_price_id
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    order
    yunoo_title
    headline
    description
    short_description
    goals
    languages
    seo_title
    og_title
    meta_description
    og_description
    header_video
    recommended_products
    argument_ids
    learning_item
    learning_item_type
    stripe_checkout_mode
    price_recurring_interval_count
    price_recurring_interval
    price
    publication_status
    user_deactivation_period_in_days
    only_show_in_available_languages
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    yunoo_title
    headline
    description
    short_description
    goals
    languages
    seo_title
    og_title
    meta_description
    og_description
    header_video
    recommended_products
    argument_ids
    learning_item
    stripe_checkout_mode
    price
    price_recurring_interval_count
    price_recurring_interval
    publication_status
    user_deactivation_period_in_days
    order
    only_show_in_available_languages
  ].freeze

  # COLLECTION_FILTERS
  # a hash that defines filters that can be used while searching via the search
  # field of the dashboard.
  #
  # For example to add an option to search for open resources by typing "open:"
  # in the search field:
  # COLLECTION_FILTERS = {
  #   for_sale: ->(resources) { resources.where(deprecated: false) },
  #   deprecated: ->(resources) { resources.where(deprecated: true) }
  # }.freeze
  COLLECTION_FILTERS = {}.freeze

  # Overwrite this method to customize how products are displayed
  # across all pages of the admin dashboard.
  #
  def display_resource(product)
    "#{product.yunoo_title} (#{humanized_money_with_symbol(product.price)})"
  end
end
