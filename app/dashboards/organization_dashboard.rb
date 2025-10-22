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
    phone: Field::String.with_options(export: false),
    organization_owner: Field::HasOne.with_options(
      searchable: true,
      searchable_fields: ['email']
    ),
    catalog: Field::BelongsTo.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.catalog_mode_multi? },
      export: false
    ),
    quotes: Field::HasMany.with_options(export: false),
    allow_quote_requests: Field::Boolean.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.stripe_active },
      export: false
    ),
    billing_detail: Field::HasOne.with_options(export: false),
    logo: Field::ActiveStorage.with_options(export: false),
    invoices: Field::HasMany.with_options(export: false),
    training_budget_total: Field::Number.with_options(
      display_attribute_if: lambda { |resource|
                                                                              resource.management_mode_budget?
                                                                            },
                                                                          export: false
    ),
    collaborators_count: Field::Number,
    tax_number: Field::String.with_options(export: false),
    valid_credits: Field::HasMany.with_options(display_attribute_if: ->(resource) { resource.management_mode_buy? }, export: false
    ),
    used_credits: Field::HasMany.with_options(display_attribute_if: ->(resource) { resource.management_mode_buy? }, export: false
    ),
    valid_grouped_organization_credits: GroupedOrganizationCreditsField.with_options(display_attribute_if: lambda { |resource|
                                                                                                             resource.management_mode_buy?
                                                                                                           }),
    used_grouped_organization_credits: GroupedOrganizationCreditsField.with_options(display_attribute_if: lambda { |resource|
                                                                                                            resource.management_mode_buy?
                                                                                                          }),
    training_budget_transactions: Field::HasMany.with_options(display_attribute_if: lambda { |resource|
                                                                                      resource.management_mode_budget?
                                                                                    }, export: false
    ),
    create_collaborator_on_lms_from_import: Field::Boolean.with_options(export: false),
    allow_buy_budget: Field::Boolean.with_options(export: false),
    enable_collaborator_upload: Field::Boolean.with_options(export: false),
    collaborators: Field::HasMany.with_options(transform_on_export: ->(field) { field.data.map(&:email).join(', ') }),
    three_sixty_learning_group_items: Field::HasMany.with_options(display_attribute_if: lambda { |_resource|
                                                                                          ActsAsTenant.current_tenant.lms_type_three_sixty_learning?
                                                                                        }, export: false
    ),
    rise_up_group_items: Field::HasMany.with_options(display_attribute_if: lambda { |_resource|
                                                                             ActsAsTenant.current_tenant.lms_type_rise_up?
                                                                           }, export: false
    ),
    rise_up_groups: Field::HasMany.with_options(display_attribute_if: lambda { |_resource|
                                                                        ActsAsTenant.current_tenant.lms_type_rise_up?
                                                                      }, export: false
    ),
    three_sixty_learning_groups: Field::HasMany.with_options(display_attribute_if: lambda { |_resource|
                                                                                     ActsAsTenant.current_tenant.lms_type_three_sixty_learning?
                                                                                   }, export: false
    ),
    payment_transactions: Field::HasMany.with_options(export: false),
    registrations: Field::HasMany.with_options(transform_on_export: ->(field) { field.data.map { |r| "#{r.user.email} - #{r.learning_item.lms_name} - #{r.created_at}" }.join(', ') }),
    management_mode: ImprovedSelectField.with_options(
      collection: Organization.present_management_modes,
      export: false
    ),
    stripe_live_customer_id: Field::String.with_options(export: false),
    stripe_test_customer_id: Field::String.with_options(export: false),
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
