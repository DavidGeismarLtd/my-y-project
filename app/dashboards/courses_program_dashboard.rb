# frozen_string_literal: true

require 'administrate/base_dashboard'

class CoursesProgramDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    id: Field::Number,
    yunoo_title: StringTranslatableField.with_options(searchable: false),
    description: TextTranslatableField.with_options(searchable: false),
    duration_in_hours: Field::Number,
    duration_in_minutes: Field::Number,
    visible: Field::Boolean,
    program: Field::BelongsTo,
    position: Field::Number,
    preview_video_url: Field::String
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    yunoo_title
    duration_in_hours
    duration_in_minutes
    visible
    position
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    yunoo_title
    duration_in_hours
    duration_in_minutes
    description
    program
    visible
    position
    preview_video_url
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    yunoo_title
    duration_in_hours
    duration_in_minutes
    description
    visible
    preview_video_url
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

  # Overwrite this method to customize how faq items are displayed
  # across all pages of the admin dashboard.
  #
  # def display_resource(faq_item)
  #   "FaqItem ##{faq_item.id}"
  # end
end
