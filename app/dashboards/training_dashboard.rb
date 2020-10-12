require "administrate/base_dashboard"

class TrainingDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    callback_form_submissions: Field::HasMany,
    image_cover_attachment: Field::HasOne,
    image_cover_blob: Field::HasOne,
    trainer: Field::BelongsTo,
    category: Field::BelongsTo,
    id: Field::Number,
    title: Field::String,
    headline: Field::String,
    description: Field::Text,
    price_in_cents: Field::Number,
    duration_in_hours: Field::Number,
    created_at: Field::DateTime,
    updated_at: Field::DateTime,
    featured: Field::Boolean,
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
  title
  trainer
  category
  price_in_cents
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
  callback_form_submissions
  image_cover_attachment
  image_cover_blob
  trainer
  category
  id
  title
  headline
  description
  price_in_cents
  duration_in_hours
  created_at
  updated_at
  featured
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
  callback_form_submissions
  image_cover_attachment
  image_cover_blob
  trainer
  category
  title
  headline
  description
  price_in_cents
  duration_in_hours
  featured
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

  # Overwrite this method to customize how trainings are displayed
  # across all pages of the admin dashboard.
  #
  # def display_resource(training)
  #   "Training ##{training.id}"
  # end
end
