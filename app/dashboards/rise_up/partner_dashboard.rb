# frozen_string_literal: true

require 'administrate/base_dashboard'

module RiseUp
  # TODO: fin a way to enable search on lms_data
  class PartnerDashboard < Administrate::BaseDashboard
    # ATTRIBUTE_TYPES
    # a hash that describes the type of each of the model's fields.
    #
    # Each different type represents an Administrate::Field object,
    # which determines how the attribute is displayed
    # on pages throughout the dashboard.
    # ATTRIBUTE_TYPES = {
    #   id: Field::Number,
    #   kind: ImprovedSelectField.with_options(
    #     collection: RiseUp::CustomHeader.present_kinds
    #   ),
    #   embedded_url: Field::String.with_options,
    #   tab_name: Field::String,
    #   parent: Field::BelongsTo.with_options(
    #     class_name: 'RiseUp::CustomHeader'
    #   ),
    #   full_width: Field::Boolean,
    #   hide_breadcrumb: Field::Boolean,
    #   open_in_new_window: Field::Boolean,
    #   rise_up_groups: Field::HasMany,
    #   lms_name: Field::String,
    #   lms_id: Field::String,
    #   jwt_secret_key_kind: Field::Select
    # }.freeze

    # COLLECTION_ATTRIBUTES
    # an array of attributes that will be displayed on the model's index page.
    # By default, it's limited to four items to reduce clutter on index pages.
    # Feel free to add, remove, or rearrange items.
    # COLLECTION_ATTRIBUTES = %i[
    #   kind
    #   parent
    #   tab_name
    #   embedded_url
    #   rise_up_groups
    #   lms_id
    # ].freeze

    # SHOW_PAGE_ATTRIBUTES
    # an array of attributes that will be displayed on the model's show page.
    # SHOW_PAGE_ATTRIBUTES = %i[
    #   kind
    #   parent
    #   tab_name
    #   embedded_url
    #   full_width
    #   hide_breadcrumb
    #   open_in_new_window
    #   rise_up_groups
    #   lms_id
    #   jwt_secret_key_kind
    # ].freeze

    # FORM_ATTRIBUTES
    # an array of attributes that will be displayed
    # on the model's form (`new` and `edit`) pages.
    # FORM_ATTRIBUTES = %i[
    #   kind
    #   parent
    #   tab_name
    #   full_width
    #   hide_breadcrumb
    #   open_in_new_window
    #   embedded_url
    #   rise_up_groups
    #   jwt_secret_key_kind
    # ].freeze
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

    def display_resource(resource)
      "#{resource.lms_name} - #{resource.lms_id}"
    end
  end
end
