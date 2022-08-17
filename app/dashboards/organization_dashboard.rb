# frozen_string_literal: true

require 'administrate/base_dashboard'

class OrganizationDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    name: Field::String,
    phone: Field::String,
    organization_owner: Field::BelongsTo,
    organization_owner_first_name: Field::String,
    organization_owner_last_name: Field::String,
    organization_owner_email: Field::Email,
    training_budget_total: Field::Number,
    organization_collaborators: Field::HasMany,
    organization_credits: Field::HasMany,
    grouped_organization_credits: GroupedOrganizationCreditsField,
    training_budget_transactions: Field::HasMany,
    create_collaborator_on_lms_from_import: Field::Boolean,
    collaborators: Field::HasMany
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    name
    training_budget_total
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    name
    phone
    organization_owner
    organization_credits
    grouped_organization_credits
    training_budget_total
    collaborators
    training_budget_transactions
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    name
    phone
    organization_owner_first_name
    organization_owner_last_name
    organization_owner_email
    create_collaborator_on_lms_from_import
  ].freeze

  # COLLECTION_FILTERS
  # a hash that defines filters that can be used while searching via the search
  # field o# frozen_string_literal: true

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
  def display_resource(resource)
    resource.name.to_s
  end
end
