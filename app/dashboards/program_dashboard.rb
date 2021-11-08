require 'administrate/base_dashboard'

class ProgramDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    image_cover: LmsImageField.with_options(
      index_preview_size: [200, 200],
      destroy_url: proc do |_namespace, _resource, attachment|
        [:image_cover_admin_program, { attachment_id: attachment.id }]
      end
    ),
    meta_description: Field::Text,
    author: Field::BelongsTo,
    products: Field::HasMany,
    courses_programs: Field::HasMany,
    header_video: Field::String,
    programs_skills: Field::HasMany,
    headline_translations: Field::HasMany.with_options(
      scope_using_resource: ->(resource, associated_class) { associated_class.where(translatable_type: 'Program', translatable_id: resource.id, key: 'headline') }
    ),
    description_translations: Field::HasMany,
    mobility_text_translations: Field::HasMany,
    languages: Field::HasMany,
    id: Field::Number,
    sessions_with_future_end_date: Field::HasMany.with_options(sort_by: :id, class_name: 'Session'),
    yunoo_title: Field::String.with_options({
                                              yunoo_title: true
                                            }),
    seo_title: Field::String,
    lms_title: Field::String.with_options({
                                            searchable: true
                                          }),
    open_for_registrations_session_presenter: Field::String.with_options(
      searchable: false
    ),
    program_recommandation: Field::BelongsTo.with_options(
      scope: -> { Program.publication_status_published }
    ),
    featured: Field::Boolean,
    headline: Field::String,
    description: Field::Trix,
    goals: Field::Trix,
    duration_in_hours: Field::Number,
    duration_in_minutes: Field::Number,
    created_at: Field::DateTime,
    updated_at: Field::DateTime,
    og_title: Field::String,
    og_description: Field::Text,
    present_session_subscription_mode: Field::String.with_options(
      searchable: false
    ),
    present_publication_status: Field::String.with_options(
      searchable: false
    ),
    publication_status: ImprovedSelectField.with_options(
      collection: Program.present_publication_status_select
    ),
    session_subscription_mode: ImprovedSelectField.with_options(
      collection: Program.present_session_subscription_modes_select
    ),
    upcoming_date: Field::Date,
    present_active_product: Field::String.with_options(
      searchable: false
    ),
    argument_ids: MultipleSelectField.with_options(
      searchable: false,
      display: :description
    )
  }.freeze

  COLLECTION_ATTRIBUTES = %i[
    image_cover
    yunoo_title
    languages
    author
    present_publication_status
    present_session_subscription_mode
    present_active_product
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    yunoo_title
    seo_title
    og_title
    meta_description
    og_description
    header_video
    lms_title
    languages
    present_publication_status
    languages
    image_cover
    headline
    description
    goals
    argument_ids
    duration_in_hours
    duration_in_minutes
    author
    created_at
    updated_at
    present_session_subscription_mode
    open_for_registrations_session_presenter
    program_recommandation
    present_active_product
    courses_programs
    programs_skills
    sessions_with_future_end_date
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    headline_translations
    yunoo_title
    seo_title
    meta_description
    og_title
    og_description
    publication_status
    languages
    image_cover
    description_translations
    goals
    argument_ids
    duration_in_hours
    duration_in_minutes
    author
    session_subscription_mode
    program_recommandation
    header_video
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
    program.yunoo_title
  end
end
