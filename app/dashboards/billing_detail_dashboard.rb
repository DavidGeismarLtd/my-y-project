# frozen_string_literal: true

require 'administrate/base_dashboard'
# TODO: search fails column billing_details.next_invoice_number does not exist
class BillingDetailDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    company_name: Field::String,
    send_invoice_after_checkout: Field::Boolean,
    line_1_address: Field::String,
    line_2_address: Field::String,
    city: Field::String,
    country: Field::String,
    email: Field::String,
    postal_code: Field::String,
    company_number: Field::String,
    tax_number: Field::String,
    invoice_prefix: Field::String,
    next_invoice_number: Field::String,
    current_increment: Field::Number
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    company_name
    tax_number
    company_number
    line_1_address
    city
    country
    postal_code
    next_invoice_number
    email
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    company_name
    tax_number
    company_number
    line_1_address
    line_2_address
    city
    country
    postal_code
    email
    invoice_prefix
    current_increment
    next_invoice_number
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    company_name
    company_number
    line_1_address
    line_2_address
    city
    country
    postal_code
    email
    send_invoice_after_checkout
    tax_number
    invoice_prefix
    current_increment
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
    'Détails de facturation'
  end
end
