require 'administrate/base_dashboard'

class ProgramDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    author: Field::BelongsTo.with_options(
      class_name: 'Author',
      searchable: true,
      searchable_field: :email
    ),
    products: Field::HasMany,
    courses: Field::HasMany,
    courses_programs: Field::HasMany,
    learning_items_skills: Field::HasMany,
    sessions_with_future_end_date: Field::HasMany.with_options(sort_by: :id, class_name: 'Session'),
    lms_title: Field::String.with_options(searchable: false),
    open_for_registrations_session_presenter: Field::String.with_options(searchable: false),
    duration_in_hours: Field::Number,
    duration_in_minutes: Field::Number,
    created_at: Field::DateTime,
    updated_at: Field::DateTime,
    present_session_subscription_mode: Field::String.with_options(searchable: false),
    session_subscription_mode: ImprovedSelectField.with_options(
      collection: Program.present_session_subscription_modes_select
    ),
    group_items: Field::HasMany,
    groups: Field::HasMany
  }.freeze

  COLLECTION_ATTRIBUTES = %i[
    lms_title
    author
    present_session_subscription_mode
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    lms_title
    duration_in_hours
    duration_in_minutes
    author
    created_at
    updated_at
    present_session_subscription_mode
    open_for_registrations_session_presenter
    courses_programs
    learning_items_skills
    sessions_with_future_end_date
    group_items
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    duration_in_hours
    duration_in_minutes
    author
    session_subscription_mode
    groups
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

  # Overwrite this method to customize how programs are displayed
  # across all pages of the admin dashboard.
  #
  def display_resource(program)
    "#{I18n.t('activerecord.models.program.one')} : #{program.lms_title[0..100]}"
  end
end
