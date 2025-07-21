# frozen_string_literal: true

require 'administrate/base_dashboard'

class GlobalConfigDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    timezone: Field::Select.with_options(
      collection: ActiveSupport::TimeZone.all.map { |timezone| [timezone.tzinfo.name, timezone.name] }
    ),
    active_google_login: Field::Boolean,
    active_facebook_login: Field::Boolean,
    stripe_tax: Field::Boolean.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_stripe? }
    ),
    stripe_checkout_allow_promo_code: Field::Boolean.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_stripe? }
    ),
    billing_details_city: Field::String,
    billing_details_company_name: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.invoicing_service_yunoo? }
    ),
    billing_details_company_number: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.invoicing_service_yunoo? }
    ),
    billing_details_country: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.invoicing_service_yunoo? }
    ),
    billing_details_current_increment: Field::Number.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.invoicing_service_yunoo? }
    ),
    billing_details_email: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.invoicing_service_yunoo? }
    ),
    billing_details_invoice_prefix: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.invoicing_service_yunoo? }
    ),
    billing_details_line_1: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.invoicing_service_yunoo? }
    ),
    billing_details_line_2: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.invoicing_service_yunoo? }
    ),
    billing_details_tax_number: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.invoicing_service_yunoo? }
    ),
    billing_details_zip_code: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.invoicing_service_yunoo? }
    ),
    billing_details_send_invoice_after_checkout: Field::Boolean,
    iban: Field::String,
    bic: Field::String,
    bank_account_name: Field::String,
    three_sixty_learning_api_key: Field::Password.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_three_sixty_learning? }
    ),
    three_sixty_learning_company_id: Field::Password.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_three_sixty_learning? }
    ),
    three_sixty_learning_sso_secret: Field::Password.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_three_sixty_learning? }
    ),
    three_sixty_learning_base_url: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_three_sixty_learning? }
    ),
    rise_up_base_url: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_rise_up? }
    ),
    moodle_api_key: Field::Password.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_moodle? }
    ),
    moodle_jwt_public_key_pem: Field::Text.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_moodle? }
    ),
    rise_up_sso_secret: Field::Password.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_rise_up? }
    ),
    rise_up_private_api_key: Field::Password.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_rise_up? }
    ),
    rise_up_public_api_key: Field::Password.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_rise_up? }
    ),
    moodle_lms_base_url: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_moodle? }
    ),
    rise_up_partner_id: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_rise_up? }
    ),
    canvas_instructure_base_url: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_canvas_instructure? }
    ),
    default_canvas_instructure_account_id: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_canvas_instructure? }
    ),
    canvas_api_access_token: Field::Password.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_canvas_instructure? }
    ),
    test_stripe_account_api_key: Field::Password.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_stripe? }
    ),
    live_stripe_account_api_key: Field::Password.with_options(
      display_attribute_if: lambda { |_resource|
                              ActsAsTenant.current_tenant.payment_processor_stripe? && ActsAsTenant.current_tenant.stripe_account_mode_live?
                            }
    ),
    test_stripe_webhook_signature: Field::Password.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_stripe? && ActsAsTenant.current_tenant.stripe_account_kind_standalone? }
    ),
    live_stripe_webhook_signature: Field::Password.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_stripe? && ActsAsTenant.current_tenant.stripe_account_kind_standalone? }
    ),
    test_paystack_private_key: Field::Password.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_paystack? }
    ),
    test_paystack_public_key: Field::Password.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_paystack? }
    ),
    live_paystack_private_key: Field::Password.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_paystack? }
    ),
    live_paystack_public_key: Field::Password.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_paystack? }
    ),
    google_map_api_key: Field::Password,
    default_currency_code: Field::String,
    default_language_code: Field::String,
    present_alternate_currencies_codes: Field::String,
    present_alternate_languages_codes: Field::String,
    support_email: Field::Email,
    support_phone_number: Field::String,
    account_owner: Field::String,
    maintenance_mode: Field::Boolean,
    send_customer_confirmation_email: Field::Boolean,
    email_recipients: Field::String,
    account_name: Field::String,
    account_subdomain: Field::String,
    backoffice_language: Field::Select.with_options(collection: %w[fr en]),
    activate_authors_module: Field::Boolean,
    google_tag_manager_container_id: Field::String,
    admin_primary_color: ColorField,
    active_languages_filter: Field::Boolean,
    active_skills_filter: Field::Boolean,
    active_checkout_types_filter: Field::Boolean,
    active_fundings_filter: Field::Boolean,
    active_entities_filter: Field::Boolean.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.entity_enabled }
    ),
    active_categories_filter: Field::Boolean,
    active_duration_filter: Field::Boolean,
    show_filters_on_homepage: Field::Boolean,
    enable_search: Field::Boolean,
    enable_contact_page: Field::Boolean,
    revocation_notice_period_in_days: Field::Number,
    subscription_grace_period_in_days: Field::Number,
    root_redirect_url: Field::String
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    account_owner
    account_name
    account_subdomain
    maintenance_mode
    default_currency_code
    default_language_code
    present_alternate_currencies_codes
    present_alternate_languages_codes
    backoffice_language
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = {
    options: %i[
      email_recipients
      backoffice_language
      activate_authors_module
      show_filters_on_homepage
      enable_search
      enable_contact_page
      active_languages_filter
      active_skills_filter
      active_checkout_types_filter
      active_fundings_filter
      active_entities_filter
      active_duration_filter
      active_categories_filter
      google_map_api_key
      timezone
      maintenance_mode
      root_redirect_url
    ],
    billing_details: %i[
      billing_details_company_name
      billing_details_company_number
      billing_details_email
      billing_details_line_1
      billing_details_line_2
      billing_details_city
      billing_details_country
      billing_details_zip_code
      billing_details_invoice_prefix
      billing_details_current_increment
      billing_details_send_invoice_after_checkout
      billing_details_tax_number
    ],
    support: %i[
      support_email
      support_phone_number
    ],
    social_logins: %i[
      active_google_login
      active_facebook_login
    ],
    lms_integration: %i[
      moodle_api_key
      moodle_lms_base_url
      moodle_jwt_public_key_pem
      three_sixty_learning_api_key
      three_sixty_learning_company_id
      three_sixty_learning_base_url
      three_sixty_learning_sso_secret
      rise_up_base_url
      rise_up_partner_id
      rise_up_sso_secret
      rise_up_private_api_key
      rise_up_public_api_key
      canvas_instructure_base_url
      canvas_api_access_token
      default_canvas_instructure_account_id
    ],
    payment_integration: %i[
      test_paystack_private_key
      test_paystack_public_key
      live_paystack_private_key
      live_paystack_public_key
      test_stripe_account_api_key
      live_stripe_account_api_key
      test_stripe_webhook_signature
      live_stripe_webhook_signature
      stripe_tax
      stripe_checkout_allow_promo_code
    ],
    subscription_config: %i[
      revocation_notice_period_in_days
      subscription_grace_period_in_days
    ],
    website_tracking: %i[
      google_tag_manager_container_id
    ],
    bank_account_details: %i[
      iban
      bic
      bank_account_name
    ],
    design_settings: %i[
      admin_primary_color
    ]
  }.freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = {
    options: %i[
      email_recipients
      backoffice_language
      activate_authors_module
      show_filters_on_homepage
      enable_search
      enable_contact_page
      active_languages_filter
      active_skills_filter
      active_checkout_types_filter
      active_fundings_filter
      active_entities_filter
      active_duration_filter
      active_categories_filter
      google_map_api_key
      timezone
      maintenance_mode
      root_redirect_url
    ],
    billing_details: %i[
      billing_details_company_name
      billing_details_company_number
      billing_details_email
      billing_details_line_1
      billing_details_line_2
      billing_details_city
      billing_details_country
      billing_details_zip_code
      billing_details_invoice_prefix
      billing_details_current_increment
      billing_details_send_invoice_after_checkout
      billing_details_tax_number
    ],
    support: %i[
      support_email
      support_phone_number
    ],
    social_logins: %i[
      active_google_login
      active_facebook_login
    ],
    lms_integration: %i[
      moodle_api_key
      moodle_lms_base_url
      three_sixty_learning_api_key
      three_sixty_learning_company_id
      three_sixty_learning_base_url
      three_sixty_learning_sso_secret
      rise_up_base_url
      rise_up_partner_id
      rise_up_sso_secret
      rise_up_private_api_key
      rise_up_public_api_key
      canvas_instructure_base_url
      canvas_api_access_token
      default_canvas_instructure_account_id
    ],
    payment_integration: %i[
      test_paystack_private_key
      test_paystack_public_key
      live_paystack_private_key
      live_paystack_public_key
      test_stripe_account_api_key
      live_stripe_account_api_key
      test_stripe_webhook_signature
      live_stripe_webhook_signature
      stripe_tax
      stripe_checkout_allow_promo_code
    ],
    subscription_config: %i[
      revocation_notice_period_in_days
      subscription_grace_period_in_days
    ],
    website_tracking: %i[
      google_tag_manager_container_id
    ],
    bank_account_details: %i[
      iban
      bic
      bank_account_name
    ],
    design_settings: %i[
      admin_primary_color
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

  def display_resource(_resource)
    I18n.t('activerecord.models.global_config.one')
  end
end
