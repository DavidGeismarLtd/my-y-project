# frozen_string_literal: true

require 'administrate/base_dashboard'
module ThreeSixtyLearning
  class GroupDashboard < Administrate::BaseDashboard
    # ATTRIBUTE_TYPES
    # a hash that describes the type of each of the model's fields.
    #
    # Each different type represents an Administrate::Field object,
    # which determines how the attribute is displayed
    # on pages throughout the dashboard.
    # TODO search breaks on name -> need to add it as a proper field
    ATTRIBUTE_TYPES = {
      name: Field::String,
      learning_items_skills: Field::HasMany
    }.freeze

    # COLLECTION_ATTRIBUTES
    # an array of attributes that will be displayed on the model's index page.
    #
    # By default, it's limited to four items to reduce clutter on index pages.
    # Feel free to add, remove, or rearrange items.
    COLLECTION_ATTRIBUTES = %i[
      name
    ].freeze

    # SHOW_PAGE_ATTRIBUTES
    # an array of attributes that will be displayed on the model's show page.
    SHOW_PAGE_ATTRIBUTES = %i[
      name
      learning_items_skills
    ].freeze

    # FORM_ATTRIBUTES
    # an array of attributes that will be displayed
    # on the model's form (`new` and `edit`) pages.
    FORM_ATTRIBUTES = %i[
      skills
    ].freeze

    # COLLECTION_FILTERS
    # a hash that defines filters that can be used while searching via the search
    # field of the dashboard.
    #
    # For example to add an option to search for open resources by typing "open:"
    # in the search field:
    # COLLECTION_FILTERS = {}.freeze

    # Overwrite this method to customize how products are displayed
    # across all pages of the admin dashboard.
    #
    def display_resource(group)
      "#{I18n.t('activerecord.models.three_sixty_learning/group.one')}  : #{group.name}"
    end
  end
end
