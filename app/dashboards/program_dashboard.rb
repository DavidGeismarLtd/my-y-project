require 'administrate/base_dashboard'

class ProgramDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    image_cover: Field::ActiveStorage,
    author: Field::BelongsTo,
    category: Field::BelongsTo,
    products: Field::HasMany,
    id: Field::Number,
    title: Field::String.with_options({
                                        searchable: true
                                      }),
    program_recommandation: Field::BelongsTo,
    headline: Field::String,
    description: Field::Trix,
    goals: Field::Trix,
    duration_in_hours: Field::Number,
    position: Field::Number,
    created_at: Field::DateTime,
    updated_at: Field::DateTime,
    featured: Field::Boolean,
    publication_status: Field::Select.with_options(collection: Program.publication_statuses.keys),
    session_subscription_mode: Field::Select.with_options(collection: Program.session_subscription_modes.keys),
    upcoming_date: Field::Date,
    dpc_number: Field::String,
    argument_ids: MultipleSelectField.with_options(
      searchable: false,
      display: :description
    )
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    title
    author
    category
    goals
    program_recommandation
    publication_status
    session_subscription_mode
    upcoming_date
    position
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    image_cover
    featured
    publication_status
    session_subscription_mode
    upcoming_date
    program_recommandation
    author
    category
    goals
    id
    title
    headline
    description
    duration_in_hours
    dpc_number
    created_at
    updated_at
    argument_ids
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    image_cover
    featured
    publication_status
    session_subscription_mode
    upcoming_date
    program_recommandation
    author
    category
    goals
    title
    headline
    description
    duration_in_hours
    dpc_number
    position
    argument_ids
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
    program.title
  end
end
