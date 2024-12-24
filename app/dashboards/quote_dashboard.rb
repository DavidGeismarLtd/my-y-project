require 'administrate/base_dashboard'
#  id                                :bigint           not null, primary key
#  billable_kind                     :string           default("individual")
#  billable_type                     :string           not null
#  city                              :string
#  currency                          :string
#  expires_at                        :datetime
#  from_city                         :string
#  from_company_name                 :string
#  from_company_number               :string
#  from_country                      :string
#  from_email                        :string
#  from_line_1                       :string
#  from_line_2                       :string
#  from_postal_code                  :string
#  from_tax_number                   :string
#  number                            :string
#  phone_number                      :string
#  status                            :string           default("draft")
#  stripe_data                       :jsonb
#  subtotal_cents                    :integer
#  to_city                           :string
#  to_company_name                   :string
#  to_company_number                 :string
#  to_contact_email                  :string
#  to_contact_first_name             :string
#  to_contact_last_name              :string
#  to_contact_phone                  :string
#  to_country                        :string
#  to_email                          :string
#  to_first_name                     :string
#  to_full_name                      :string
#  to_last_name                      :string
#  to_line_1                         :string
#  to_line_2                         :string
#  to_phone                          :string           not null
#  to_postal_code                    :string
#  to_tax_number                     :string
#  total_cents                       :integer
#  total_discount_cents              :integer
#  total_tax_cents                   :integer
#  total_with_tax_and_discount_cents :integer          default(0), not null
#  total_with_tax_cents              :integer
#  total_without_tax_cents           :integer
#  created_at                        :datetime         not null
#  updated_at                        :datetime         not null
#  account_id                        :bigint           not null
#  billable_id                       :bigint           not null
#  stripe_quote_id                   :string
#  user_id                           :bigint           not null
class QuoteDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    stripe_quote_id: Field::String,
    id: Field::Number,
    status: ImprovedSelectField.with_options(collection: Quote.present_statuses),
    from_company_name: Field::String,
    from_email: Field::String,
    from_line_1: Field::String,
    from_line_2: Field::String,
    from_city: Field::String,
    from_country: Field::String,
    from_postal_code: Field::String,
    from_tax_number: Field::String,
    to_company_name: Field::String,
    to_email: Field::String,
    to_first_name: Field::String,
    to_last_name: Field::String,
    to_line_1: Field::String,
    to_line_2: Field::String,
    to_city: Field::String,
    to_country: Field::String,
    to_postal_code: Field::String,
    to_tax_number: Field::String,
    to_phone: Field::String,
    to_contact_email: Field::String,
    to_contact_first_name: Field::String,
    to_contact_last_name: Field::String,
    to_contact_phone: Field::String,
    total_cents: Field::Number,
    total_discount_cents: Field::Number,
    total_tax_cents: Field::Number,
    total_with_tax_and_discount_cents: Field::Number,
    total_with_tax_cents: Field::Number,
    total_without_tax_cents: Field::Number,
    total_without_tax: Field::Number.with_options(
      prefix: -> { Utilities.shop_currency_symbol },
      decimals: 2
    ),
    # TO DO prefix is not dynamic based on the account
    total_tax: Field::Number.with_options(
      prefix: -> { Utilities.shop_currency_symbol },
      decimals: 2
    ),
    total_discount: Field::Number.with_options(
      prefix: -> { Utilities.shop_currency_symbol },
      decimals: 2
    ),
    created_at: Field::DateTime.with_options(format: '%Y-%m-%d'),
    updated_at: Field::DateTime.with_options(format: '%Y-%m-%d'),
    billable: Field::Polymorphic,
    billable_kind: ImprovedSelectField.with_options(collection: Quote.present_billable_kinds),
    number: Field::String,
    invoice: Field::HasOne,
    purchase_order_number: Field::String,
    pdf_record: Field::ActiveStorage
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    created_at
    status
    billable_kind
    to_first_name
    to_last_name
    to_company_name
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    stripe_quote_id
    status
    from_company_name
    from_email
    from_line_1
    from_line_2
    from_city
    from_country
    from_postal_code
    from_tax_number
    to_company_name
    to_email
    to_first_name
    to_last_name
    to_line_1
    to_line_2
    to_city
    to_country
    to_postal_code
    to_tax_number
    to_phone
    to_contact_email
    to_contact_first_name
    to_contact_last_name
    to_contact_phone
    total_without_tax
    total_discount
    total_tax
    created_at
    updated_at
    billable
    billable_kind
    number
    invoice
    purchase_order_number
    pdf_record
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    status
    from_company_name
    from_email
    from_first_name
    from_last_name
    from_line_1
    from_line_2
    from_city
    from_country
    from_postal_code
    from_tax_number
    to_company_name
    to_email
    to_first_name
    to_last_name
    to_line_1
    to_line_2
    to_city
    to_country
    to_postal_code
    to_tax_number
    to_phone
    to_contact_email
    to_contact_first_name
    to_contact_last_name
    to_contact_phone
    total_cents
    total_discount_cents
    total_tax_cents
    total_with_tax_and_discount_cents
    total_with_tax_cents
    total_without_tax_cents
    created_at
    updated_at
    billable
    billable_kind
    number
    invoice
    pdf_record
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

  # Overwrite this method to customize how quotes are displayed
  # across all pages of the admin dashboard.
  #
  # def display_resource(quote)
  #   "Quote ##{quote.id}"
  # end
end
