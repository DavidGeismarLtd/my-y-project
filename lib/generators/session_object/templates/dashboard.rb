# frozen_string_literal: true

require 'administrate/base_dashboard'

module <%= @lms_name.classify %>
  class <%= name.classify %>Dashboard < Administrate::BaseDashboard
    # ATTRIBUTE_TYPES
    # a hash that describes the type of each of the model's fields.
    #
    # Each different type represents an Administrate::Field object,
    # which determines how the attribute is displayed
    # on pages throughout the dashboard.
    ATTRIBUTE_TYPES = {
      lms_name: Field::String,
      lms_id: Field::String,
      <%=  options[:belongs_to].underscore %>: Field::BelongsTo.with_options(
        searchable: true,
        searchable_fields: ['title']
      ),
      start_date: Field::Date.with_options(
        searchable: false
      ),
      end_date: Field::Date.with_options(
        searchable: false
      ),
      fully_booked: Field::Boolean,
      details: Field::Mobility::Text.with_options(searchable: false)
    }.freeze

    # COLLECTION_ATTRIBUTES
    # an array of attributes that will be displayed on the model's index page.
    # By default, it's limited to four items to reduce clutter on index pages.
    # Feel free to add, remove, or rearrange items.
    COLLECTION_ATTRIBUTES = %i[
      lms_name
      lms_id
      <%=  options[:belongs_to].underscore %>
      start_date
      end_date
      fully_booked
    ].freeze

    # SHOW_PAGE_ATTRIBUTES
    # an array of attributes that will be displayed on the model's show page.
    SHOW_PAGE_ATTRIBUTES = %i[
      lms_name
      <%=  options[:belongs_to].underscore %>
      lms_id
      start_date
      end_date
    ].freeze

    # FORM_ATTRIBUTES
    # an array of attributes that will be displayed
    # on the model's form (`new` and `edit`) pages.
    FORM_ATTRIBUTES = %i[].freeze

    # COLLECTION_FILTERS
    # a hash that defines filters that can be used while searching via the search
    # field of the dashboard.
    COLLECTION_FILTERS = {}.freeze

    # Overwrite this method to customize how programs are displayed
    # across all pages of the admin dashboard.
    def display_resource(<%= name.underscore %>)
      "#{I18n.t('activerecord.models.<%= @lms_name.underscore %>/<%= name.underscore %>.one')}  : #{<%= name.underscore %>.lms_name}"
    end
  end
end
