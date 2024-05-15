# frozen_string_literal: true

require 'administrate/base_dashboard'

class SubscriptionDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    id: Field::Number,
    current_period_start: Field::DateTime.with_options(format: '%d/%m/%Y %H:%M:%S'),
    current_period_end: Field::DateTime.with_options(format: '%d/%m/%Y %H:%M:%S'),
    start_date: Field::DateTime.with_options(format: '%d/%m/%Y %H:%M:%S'),
    cancel_at: Field::DateTime.with_options(format: '%d/%m/%Y %H:%M:%S'),
    canceled_at: Field::DateTime.with_options(format: '%d/%m/%Y %H:%M:%S'),
    status: Field::String,
    user: Field::BelongsTo,
    registrations: Field::HasMany,
    access_histories: Field::HasMany,
    forced_revocation_link: Field::HasOne,
    invoices: Field::HasMany
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    current_period_start
    current_period_end
    start_date
    cancel_at
    canceled_at
    status
    user
    registrations
    access_histories
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    current_period_start
    current_period_end
    start_date
    cancel_at
    canceled_at
    status
    user
    registrations
    access_histories
    forced_revocation_link
    invoices
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed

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
end
