require 'administrate/base_dashboard'

class RegistrationRequestDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    id: Field::Number,
    account: Field::BelongsTo,
    billable: Field::Polymorphic,
    billable_kind: ImprovedSelectField.with_options(collection: RegistrationRequest.present_billable_kinds),
    line_items: Field::HasMany.with_options(class_name: 'LineItem'),
    data: Field::JSONB.with_options(
      transform: [:parse_json]
    ),
    status: ImprovedSelectField.with_options(
      collection: RegistrationRequest.present_statuses,
      include_blank: true
    ),
    rejection_reason: Field::Text.with_options(
      display_attribute_if: ->(resource) { resource.status_rejected? }
    ),
    user: Field::BelongsTo,
    created_at: Field::DateTime.with_options(
      format: '%Y-%m-%d %H:%M'
    ),
    stripe_payment_link_id: Field::String.with_options(
      searchable: false,
      display_attribute_if: ->(resource) { resource.account.payment_processor_stripe? }
    ),
    stripe_payment_link_url: Field::String.with_options(
      searchable: false,  
      display_attribute_if: ->(resource) { resource.account.payment_processor_stripe? }
    ),
    documents: Field::ActiveStorage.with_options(
      display_attribute_if: ->(resource) { resource.documents.attached? }
    ),
    registrations: Field::HasMany,
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    created_at
    status
    billable
    billable_kind
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    status
    rejection_reason
    billable
    billable_kind
    user
    data
    documents 
    line_items
    stripe_payment_link_id
    stripe_payment_link_url
    created_at
    registrations
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    status
  ].freeze
  
  # pretty cool
  COLLECTION_FILTERS = {
    pending: ->(resources) { resources.status_pending }
  }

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

  # Overwrite this method to customize how registration requests are displayed
  # across all pages of the admin dashboard.
  #
  def display_resource(registration_request)
    "#{I18n.t('activerecord.models.registration_request.one')} ##{registration_request.id}"
  end
end
