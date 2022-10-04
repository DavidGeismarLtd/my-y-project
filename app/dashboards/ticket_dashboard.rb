# frozen_string_literal: true

require 'administrate/base_dashboard'

class TicketDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    id: Field::Number,
    email: Field::String,
    company_name: Field::String,
    first_name: Field::String,
    last_name: Field::String,
    phone_number: Field::String,
    message: Field::Text,
    status: ImprovedSelectField.with_options(
      collection: Ticket.present_status_select
    ),
    contact_level: ImprovedSelectField.with_options(
      collection: Ticket.present_contact_level_select
    ),
    contact_kind: ImprovedSelectField.with_options(
      collection: Ticket.present_contact_kind_select
    ),
    kind: ImprovedSelectField.with_options(
      collection: Ticket.present_kind_select
    ),
    customer: Field::BelongsTo,
    product: Field::BelongsTo,
    sent_at: Field::String,
    created_at: Field::DateTime,
    updated_at: Field::DateTime,
    learners_count: ImprovedSelectField.with_options(
      collection: Ticket.present_learners_count_select
    )
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    kind
    status
    email
    first_name
    last_name
    company_name
    product
    sent_at
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    kind
    status
    email
    first_name
    last_name
    company_name
    phone_number
    learners_count
    message
    customer
    contact_level
    contact_kind
    sent_at
    product
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    kind
    status
    email
    first_name
    last_name
    company_name
    phone_number
    learners_count
    message
    customer
    contact_level
    contact_kind
    product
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
end
