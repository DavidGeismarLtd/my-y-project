# frozen_string_literal: true

require 'administrate/base_dashboard'

class AppStyleDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    logo_1x1: Field::ActiveStorage,
    app_logo: Field::ActiveStorage,
    app_logo_footer: Field::ActiveStorage,
    app_favicon: Field::ActiveStorage,
    background_gradient_start: ColorField,
    background_gradient_end: ColorField,
    font_href: Field::String,
    font_css_rule: Field::String,
    btn_primary_background_color: ColorField,
    btn_primary_text_color: ColorField,
    btn_secondary_background_color: ColorField,
    btn_secondary_text_color: ColorField,
    btn_tertiary_background_color: ColorField,
    btn_tertiary_text_color: ColorField,
    text_color_on_gradient: ColorField,
    base_text_color: ColorField,
    tag_background_color: ColorField,
    tag_text_color: ColorField,
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    app_logo
    base_text_color
    btn_primary_background_color
    btn_primary_text_color
    btn_secondary_background_color
    btn_secondary_text_color
    background_gradient_start
    background_gradient_end
    text_color_on_gradient
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = {
    logos: %i[
      logo_1x1
      app_logo
      app_logo_footer
      app_favicon
    ],
    colors: %i[
      base_text_color
      background_gradient_start
      background_gradient_end
      text_color_on_gradient
      btn_primary_background_color
      btn_primary_text_color
      btn_secondary_background_color
      btn_secondary_text_color
      btn_tertiary_background_color
      btn_tertiary_text_color
      tag_background_color
    ],
    font: %i[
      font_href
      font_css_rule
    ]
  }.freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = {
    logos: %i[
      app_logo
      app_logo_footer
      logo_1x1
      app_favicon
    ],
    colors: %i[
      base_text_color
      background_gradient_start
      background_gradient_end
      text_color_on_gradient
      btn_primary_background_color
      btn_primary_text_color
      btn_secondary_background_color
      btn_secondary_text_color
      btn_tertiary_background_color
      btn_tertiary_text_color
      tag_background_color
    ],
    font: %i[
      font_href
      font_css_rule
    ]
  }.freeze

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

  # Overwrite this method to customize how authors are displayed
  # across all pages of the admin dashboard.
  #

  #'common.app_style.personalisation'

  def display_resource(_resource)
    'Styles'
  end
end
