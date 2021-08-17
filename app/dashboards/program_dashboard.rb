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
    products: Field::HasMany,
    courses_programs: Field::HasMany,
    programs_skills: Field::HasMany,
    id: Field::Number,
    title: Field::String.with_options({
                                        searchable: true
                                      }),
    lms_title: Field::String.with_options({
                                            searchable: true
                                          }),
    program_recommandation: Field::BelongsTo,
    featured: Field::Boolean,
    headline: Field::String,
    description: Field::Trix,
    goals: Field::Trix,
    duration_in_hours: Field::Number,
    created_at: Field::DateTime,
    updated_at: Field::DateTime,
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

  %w[collection show_page form].each do |page|
    define_method "#{page}_attributes" do
      config = DashboardsConfig.instance.find_by_name(:program)
      attributes = config[page]
      tenant = ActsAsTenant.current_tenant
      plan_attributes = tenant ? attributes[tenant.active_plan.name].map(&:to_sym) : []
      plan_attributes += attributes['site'].map(&:to_sym) if tenant&.has_active_site?
      plan_attributes
    end
  end
  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = new.collection_attributes.freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = new.show_page_attributes.freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = new.form_attributes.freeze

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
