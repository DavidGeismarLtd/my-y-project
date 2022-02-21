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
    meta_description: TextTranslatableField.with_options({
                                                           searchable: false
                                                         }),
    headline: StringTranslatableField.with_options({
                                                     searchable: false
                                                   }),
    description: TrixTranslatableField.with_options({
                                                      searchable: false
                                                    }),
    short_description: StringTranslatableField.with_options({
                                                              searchable: false
                                                            }),
    best_seller_tag: Field::Boolean,
    goals: TrixTranslatableField,
    og_title: StringTranslatableField.with_options({
                                                     searchable: false
                                                   }),
    og_description: TextTranslatableField.with_options({
                                                         searchable: false
                                                       }),
    seo_title: StringTranslatableField.with_options({
                                                      searchable: false
                                                    }),
    author: Field::BelongsTo.with_options(
      class_name: 'Author',
      searchable: true,
      searchable_field: :email
    ),
    products: Field::HasMany,
    courses_programs: Field::HasMany,
    header_video: Field::String,
    programs_skills: Field::HasMany,
    languages: Field::HasMany,
    id: Field::Number,
    sessions_with_future_end_date: Field::HasMany.with_options(sort_by: :id, class_name: 'Session'),
    yunoo_title: StringTranslatableField.with_options({
                                                        searchable: false
                                                      }),
    lms_title: Field::String.with_options({
                                            searchable: true
                                          }),
    open_for_registrations_session_presenter: Field::String.with_options(
      searchable: false
    ),
    recommended_programs: Field::HasMany.with_options(
      scope: -> { Program.publication_status_published }
    ),
    duration_in_hours: Field::Number,
    duration_in_minutes: Field::Number,
    created_at: Field::DateTime,
    updated_at: Field::DateTime,
    present_session_subscription_mode: Field::String.with_options(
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
    author
    publication_status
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
    publication_status
    image_cover
    headline
    description
    short_description
    goals
    best_seller_tag
    argument_ids
    duration_in_hours
    duration_in_minutes
    author
    created_at
    updated_at
    present_session_subscription_mode
    open_for_registrations_session_presenter
    recommended_programs
    present_active_product
    courses_programs
    programs_skills
    sessions_with_future_end_date
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    yunoo_title
    headline
    description
    short_description
    goals
    best_seller_tag
    seo_title
    meta_description
    og_title
    og_description
    publication_status
    languages
    image_cover
    argument_ids
    duration_in_hours
    duration_in_minutes
    author
    session_subscription_mode
    recommended_programs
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
    program.lms_title
  end
end
