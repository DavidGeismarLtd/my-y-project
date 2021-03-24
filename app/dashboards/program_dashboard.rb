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
    id: Field::Number,
    title: Field::String.with_options({
                                        searchable: true
                                      }),
    program_recommandation: Field::BelongsTo,
    featured: Field::Boolean,
    headline: Field::String,
    description: Field::Trix,
    goals: Field::Trix,
    duration_in_hours: Field::Number,
    position: Field::Number,
    created_at: Field::DateTime,
    updated_at: Field::DateTime,
    publication_status: Field::Select.with_options(collection: Program.publication_statuses.keys),
    session_subscription_mode: Field::Select.with_options(collection: Program.session_subscription_modes.keys),
    upcoming_date: Field::Date,
    argument_ids: MultipleSelectField.with_options(
      searchable: false,
      display: :description
    )
  }.freeze

  %w[collection show_page form].each do |page|
    define_singleton_method "#{page}_attributes" do
      path = Rails.root.join('app', 'dashboards', 'fields', "#{to_s.gsub('Dashboard', '').downcase}.yml")
      file = File.read(path)
      attributes = YAML.safe_load(file)[page]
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
  COLLECTION_ATTRIBUTES = collection_attributes.freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = show_page_attributes.freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = form_attributes.freeze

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
