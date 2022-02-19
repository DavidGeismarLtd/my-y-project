# frozen_string_literal: true

require 'administrate/base_dashboard'

class GroupDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    name: Field::String,
    image_cover: LmsImageField.with_options(
      index_preview_size: [200, 200],
      destroy_url: proc do |_namespace, _resource, attachment|
        [:image_cover_admin_program, { attachment_id: attachment.id }]
      end
    ),
    meta_description: TextTranslatableField,
    headline: StringTranslatableField,
    description: TrixTranslatableField,
    short_description: StringTranslatableField,
    goals: TrixTranslatableField,
    og_title: StringTranslatableField,
    og_description: TextTranslatableField,
    seo_title: StringTranslatableField,
    argument_ids: MultipleSelectField.with_options(
      searchable: false,
      display: :description
    ),
    yunoo_title: StringTranslatableField.with_options({
                                                        searchable: false
                                                      })
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    name
    meta_description
    headline
    description
    short_description
    goals
    og_title
    og_description
    seo_title
    yunoo_title
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    name
    meta_description
    headline
    description
    short_description
    goals
    og_title
    og_description
    seo_title
    yunoo_title
    argument_ids
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    meta_description
    headline
    description
    short_description
    goals
    og_title
    og_description
    seo_title
    yunoo_title
    argument_ids
  ].freeze

  # COLLECTION_FILTERS
  # a hash that defines filters that can be used while searching via the search
  # field of the dashboard.
  #
  # For example to add an option to search for open resources by typing "open:"
  # in the search field:
  # COLLECTION_FILTERS = {
  #   for_sale: ->(resources) { resources.where(deprecated: false) },
  #   deprecated: ->(resources) { resources.where(deprecated: true) }
  # }.freeze
  # COLLECTION_FILTERS = {}.freeze

  # Overwrite this method to customize how products are displayed
  # across all pages of the admin dashboard.
  #
  def display_resource(group)
    "Group : #{group.name}"
  end
end
