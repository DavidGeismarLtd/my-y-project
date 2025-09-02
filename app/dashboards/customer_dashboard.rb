# frozen_string_literal: true

require 'administrate/base_dashboard'

class CustomerDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    id: Field::Number,
    email: Field::String,
    lms_email: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_three_sixty_learning? }
    ),
    first_name: Field::String,
    last_name: Field::String,
    encrypted_password: Field::String.with_options(export: false),
    payment_transactions: Field::HasMany,
    registrations: Field::HasMany,
    tax_number: Field::String,
    reset_password_token: Field::String.with_options(export: false),
    reset_password_sent_at: Field::DateTime,
    remember_created_at: Field::DateTime,
    created_at: Field::DateTime,
    updated_at: Field::DateTime,
    invitation_sent_at: Field::DateTime,
    stripe_live_customer_id: Field::String,
    stripe_test_customer_id: Field::String,
    custom_field_values: Field::HasMany.with_options(export: false),
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    email
    first_name
    last_name
    created_at
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    email
    lms_email
    first_name
    last_name
    tax_number
    created_at
    payment_transactions
    registrations
    stripe_live_customer_id
    stripe_test_customer_id
    custom_field_values
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    email
    first_name
    last_name
    tax_number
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

  # Overwrite this method to customize how users are displayed
  # across all pages of the admin dashboard.
  #
  def display_resource(user)
    user.email
  end
end
