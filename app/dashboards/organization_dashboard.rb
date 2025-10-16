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
    organization_owner: Field::HasOne.with_options(
      searchable: true,
      searchable_fields: ['email']
    ),
    catalog: Field::BelongsTo.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.catalog_mode_multi? }
    ),
    quotes: Field::HasMany,
    allow_quote_requests: Field::Boolean.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.stripe_active }
    ),
    billing_detail: Field::HasOne,
    logo: Field::ActiveStorage,
    invoices: Field::HasMany,
    training_budget_total: Field::Number.with_options(display_attribute_if: lambda { |resource|
                                                                              resource.management_mode_budget?
                                                                            }),
    collaborators_count: Field::Number,
    tax_number: Field::String,
    organization_collaborators: Field::HasMany,
    valid_credits: Field::HasMany.with_options(display_attribute_if: ->(resource) { resource.management_mode_buy? }),
    used_credits: Field::HasMany.with_options(display_attribute_if: ->(resource) { resource.management_mode_buy? }),
    valid_grouped_organization_credits: GroupedOrganizationCreditsField.with_options(display_attribute_if: lambda { |resource|
                                                                                                             resource.management_mode_buy?
                                                                                                           }),
    used_grouped_organization_credits: GroupedOrganizationCreditsField.with_options(display_attribute_if: lambda { |resource|
                                                                                                            resource.management_mode_buy?
                                                                                                          }),
    training_budget_transactions: Field::HasMany.with_options(display_attribute_if: lambda { |resource|
                                                                                      resource.management_mode_budget?
                                                                                    }),
    create_collaborator_on_lms_from_import: Field::Boolean,
    allow_buy_budget: Field::Boolean,
    enable_collaborator_upload: Field::Boolean,
    collaborators: Field::HasMany,
    three_sixty_learning_group_items: Field::HasMany.with_options(display_attribute_if: lambda { |_resource|
                                                                                          ActsAsTenant.current_tenant.lms_type_three_sixty_learning?
                                                                                        }),
    rise_up_group_items: Field::HasMany.with_options(display_attribute_if: lambda { |_resource|
                                                                             ActsAsTenant.current_tenant.lms_type_rise_up?
                                                                           }),
    rise_up_groups: Field::HasMany.with_options(display_attribute_if: lambda { |_resource|
                                                                        ActsAsTenant.current_tenant.lms_type_rise_up?
                                                                      }),
    three_sixty_learning_groups: Field::HasMany.with_options(display_attribute_if: lambda { |_resource|
                                                                                     ActsAsTenant.current_tenant.lms_type_three_sixty_learning?
                                                                                   }),
    payment_transactions: Field::HasMany,
    registrations: Field::HasMany,
    management_mode: ImprovedSelectField.with_options(
      collection: Organization.present_management_modes
    ),
    stripe_live_customer_id: Field::String,
    stripe_test_customer_id: Field::String,
    custom_field_values: Field::HasMany.with_options(export: false),
    multilingual: Field::Boolean
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    name
    organization_owner
    collaborators_count
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = {
    general_informations: %i[
      logo
      name
      tax_number
      phone
      organization_owner
      custom_field_values
    ],
    catalog_and_collaborators: %i[
      catalog
      collaborators
    ],
    billing_details: %i[
      billing_detail
    ],
    configuration: %i[
      allow_buy_budget
      allow_quote_requests
      enable_collaborator_upload
      create_collaborator_on_lms_from_import
    ],
    lms_configuration: %i[
      three_sixty_learning_group_items
      rise_up_group_items
      multilingual
    ],
    consumption: %i[
      valid_grouped_organization_credits
      valid_credits
      used_grouped_organization_credits
      used_credits
      training_budget_total
      training_budget_transactions
    ],
    financials: %i[
      payment_transactions
      registrations
      quotes
      invoices
    ],
    stripe_configuration: %i[
      stripe_live_customer_id
      stripe_test_customer_id
    ]
  }.freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = {
    general_informations: %i[
      logo
      name
      tax_number
      phone
      catalog
    ],
    configuration: %i[
      enable_collaborator_upload
      create_collaborator_on_lms_from_import
      multilingual
    ],
    lms_configuration: %i[
      rise_up_groups
      three_sixty_learning_groups
    ]
  }.freeze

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
    "#{I18n.t('activerecord.models.organization.one')} : #{resource.name}"
  end
end
