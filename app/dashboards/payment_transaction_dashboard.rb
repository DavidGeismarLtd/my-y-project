# frozen_string_literal: true

require 'administrate/base_dashboard'

class PaymentTransactionDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    id: Field::String,
    user: Field::BelongsTo.with_options(
      searchable: true,
      searchable_fields: ['email']
    ),
    mode: Field::String,
    organization: Field::BelongsTo.with_options(
      searchable: true,
      searchable_fields: ['name'],
      transform_on_export: ->(field) { field.data&.name }
    ),
    registrations: Field::HasMany.with_options(export: false),
    total_with_tax: Field::Number.with_options(
      prefix: -> { Utilities.shop_currency_symbol },
      decimals: 2
    ),
    subscription: Field::HasOne,
    products: Field::HasMany.with_options(searchable: false),
    product_ids: Field::String.with_options(searchable: false),
    total_without_tax: Field::Number.with_options(
      prefix: -> { Utilities.shop_currency_symbol },
      decimals: 2
    ),
    # TO DO prefix is not dynamic based on the account
    total_tax: Field::Number.with_options(
      prefix: -> { Utilities.shop_currency_symbol },
      decimals: 2
    ),
    total_discount: Field::Number.with_options(
      prefix: -> { Utilities.shop_currency_symbol },
      decimals: 2
    ),
    lms_learning_item_names: Field::String.with_options(searchable: false),
    stripe_charge_ids: Field::String.with_options(searchable: false),
    discount_coupons: Field::String.with_options(searchable: false),
    invoice: Field::HasOne.with_options(export: false),
    created_at: Field::DateTime.with_options(transform_on_export: ->(field) { field.data.strftime('%d/%m/%Y') })
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    id
    mode
    user
    organization
    total_with_tax
    total_without_tax
    total_tax
    total_discount
    created_at
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    mode
    user
    organization
    invoice
    subscription
    registrations
    total_with_tax
    total_without_tax
    total_tax
    total_discount
    created_at
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    user
    registrations
    total_with_tax_cents
    total_without_tax_cents
    total_tax_cents
    total_discount_cents
    created_at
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

  # Overwrite this method to customize how registrations are displayed
  # across all pages of the admin dashboard.
  #
  # def display_resource(registration)
  #   "Registration ##{registration.id}"
  # end
end
