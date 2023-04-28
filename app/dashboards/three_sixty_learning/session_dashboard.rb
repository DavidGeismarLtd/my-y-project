# frozen_string_literal: true

require 'administrate/base_dashboard'

module ThreeSixtyLearning
  # TODO: fin a way to enable search on lms_data
  class SessionDashboard < Administrate::BaseDashboard
    # ATTRIBUTE_TYPES
    # a hash that describes the type of each of the model's fields.
    #
    # Each different type represents an Administrate::Field object,
    # which determines how the attribute is displayed
    # on pages throughout the dashboard.
    ATTRIBUTE_TYPES = {
      id: Field::Number,
      program: Field::BelongsTo.with_options(
        searchable: true,
        searchable_fields: ['title']
      ),
      hasUserLimit: Field::Boolean.with_options(
        searchable: false
      ),
      userLimit: Field::Number.with_options(
        searchable: false
      ),
      start_date: Field::Date.with_options(
        searchable: false
      ),
      end_date: Field::Date.with_options(
        searchable: false
      ),
      fully_booked: Field::Boolean,
      details: TextTranslatableField.with_options(searchable: false)
    }.freeze

    # COLLECTION_ATTRIBUTES
    # an array of attributes that will be displayed on the model's index page.
    # By default, it's limited to four items to reduce clutter on index pages.
    # Feel free to add, remove, or rearrange items.
    COLLECTION_ATTRIBUTES = %i[
      program
      hasUserLimit
      userLimit
      start_date
      end_date
      fully_booked
    ].freeze

    # SHOW_PAGE_ATTRIBUTES
    # an array of attributes that will be displayed on the model's show page.
    SHOW_PAGE_ATTRIBUTES = %i[
      program
      hasUserLimit
      userLimit
      start_date
      end_date
      details
      fully_booked
    ].freeze

    # FORM_ATTRIBUTES
    # an array of attributes that will be displayed
    # on the model's form (`new` and `edit`) pages.
    FORM_ATTRIBUTES = %i[
      details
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

    def display_resource(session)
      "#{I18n.t('activerecord.models.three_sixty_learning/session.one')} : #{session.program.name} : #{session.start_date.strftime('%d/%m/%Y')} - #{session.end_date.strftime('%d/%m/%Y')}"
    end
  end
end
