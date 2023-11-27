require "administrate/base_dashboard"

class PaymentLinkDashboard < Administrate::BaseDashboard
  
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    cancel_url: Field::String,
    description: Field::Text,
    line_items: LineItemField,
    name: Field::String,
    organization: Field::BelongsTo,
    payment_transaction: Field::HasOne,
    registration_request: Field::BelongsTo,
    remainder_to_pay_cents: MoneyField.with_options(
      code: -> { ActsAsTenant.current_tenant.default_currency_code }
    ),
    status: Field::String,
    success_url: Field::String,
    user: Field::BelongsTo,
    rise_up_sessions: Field::HasMany.with_options(
      export: false,
      class_name: 'RiseUp::Session',
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_rise_up? }
    ),
    rise_up_session_groups: Field::HasMany.with_options(
      export: false,
      class_name: 'RiseUp::SessionGroup',
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_rise_up? }
    ),
    rise_up_groups: Field::HasMany.with_options(
      export: false,
      class_name: 'RiseUp::Group',
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_rise_up? }
    ),
    rise_up_products_session_groups: Field::HasMany.with_options(
      export: false,
      class_name: 'RiseUp::SessionGroup',
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_rise_up? }
    ),
    three_sixty_learning_groups: Field::HasMany.with_options(
      export: false,
      class_name: 'ThreeSixtyLearning::Group',
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_three_sixty_learning? }
    ),
    rise_up_training: Field::HasMany.with_options(
      export: false,
      class_name: 'RiseUp::Training',
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_rise_up? }
    ),
    rise_up_training_paths: Field::HasMany.with_options(
      export: false,
      class_name: 'RiseUp::TrainingPath',
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_rise_up? }
    ),
    moodle_courses: Field::HasMany.with_options(
      export: false,
      class_name: 'Moodle::Course',
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_moodle? }
    ),
    moodle_groups: Field::HasMany.with_options(
      export: false,
      class_name: 'Moodle::Group',
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_moodle? }
    ),
    three_sixty_learning_sessions: Field::HasMany.with_options(
      export: false,
      class_name: 'ThreeSixtyLearning::Session',
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_three_sixty_learning? }
    ),
    three_sixty_learning_path_sessions: Field::HasMany.with_options(
      export: false,
      class_name: 'ThreeSixtyLearning::PathSession',
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_three_sixty_learning? }
    ),
    created_at: Field::DateTime,
    updated_at: Field::DateTime,
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    cancel_url
    description
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    cancel_url
    description
    line_items
    name
    organization
    payment_transaction
    registration_request
    status
    success_url
    user
    three_sixty_learning_sessions
    three_sixty_learning_path_sessions
    three_sixty_learning_groups
    rise_up_session_groups
    rise_up_groups
    remainder_to_pay_cents
    created_at
    updated_at
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    cancel_url
    description
    remainder_to_pay_cents
    line_items
    name
    organization
    payment_transaction
    registration_request
    status
    success_url
    user
    three_sixty_learning_sessions
    three_sixty_learning_path_sessions
    three_sixty_learning_groups
    rise_up_session_groups
    rise_up_groups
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

  # Overwrite this method to customize how payment links are displayed
  # across all pages of the admin dashboard.
  #
  # def display_resource(payment_link)
  #   "PaymentLink ##{payment_link.id}"
  # end
end
