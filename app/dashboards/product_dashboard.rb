# frozen_string_literal: true

require 'administrate/base_dashboard'

class ProductDashboard < Administrate::BaseDashboard
  include MoneyRails::ActionViewExtension
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    id: Field::String,
    allow_online_payment: Field::Boolean.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_active? }
    ),
    quote_request: Field::Boolean.with_options(
      display_attribute_if: lambda { |_resource|
                              ActsAsTenant.current_tenant.payment_processor_active? && ActsAsTenant.current_tenant.payment_processor_stripe?
                            }
    ),
    redirect_to_contact_form_for_registration: Field::Boolean.with_options(
      display_attribute_if: lambda { |_resource|
                              ActsAsTenant.current_tenant.lms_type_three_sixty_learning?
                            }
    ),
    categories_products: Field::HasMany.with_options(export: false),
    categories: Field::HasMany.with_options(export: false),
    slug: Field::String.with_options(searchable: true),
    # cannot be made searchable ...
    learning_item: Field::Polymorphic.with_options(
      export: false,
      classes: [
        ThreeSixtyLearning::Group,
        ThreeSixtyLearning::Program,
        ThreeSixtyLearning::Path,
        RiseUp::Training,
        RiseUp::TrainingPath,
        RiseUp::Group,
        Moodle::Group,
        Moodle::Course,
        CanvasInstructure::Course
        # INSERT_NEW_LMS_LEARNING_ITEM_CLASS
      ],
      # scope: -> { learning_item_scope },
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.has_lms? }
    ),
    rise_up_sessions: Field::HasMany.with_options(
      export: false,
      class_name: 'RiseUp::Session',
      scope: -> { RiseUp::Session.where(lifecycle: 'live').order(lms_name: :asc) },
      display_attribute_if: lambda { |_resource|
                              ActsAsTenant.current_tenant.lms_type_rise_up? && ActsAsTenant.current_tenant.rise_up_session_mode_session?
                            }
    ),
    rise_up_session_groups: Field::HasMany.with_options(
      export: false,
      class_name: 'RiseUp::SessionGroup',
      scope: -> { RiseUp::SessionGroup.where(lifecycle: 'live').order(lms_name: :asc) },
      display_attribute_if: lambda { |_resource|
                              ActsAsTenant.current_tenant.lms_type_rise_up? && ActsAsTenant.current_tenant.rise_up_session_mode_session_group?
                            }
    ),
    rise_up_groups: Field::HasMany.with_options(
      export: false,
      class_name: 'RiseUp::Group',
      scope: -> { RiseUp::Group.where(lifecycle: 'live').order(lms_name: :asc) },
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_rise_up? }
    ),
    rise_up_products_session_groups: Field::HasMany.with_options(
      export: false,
      class_name: 'RiseUp::SessionGroup',
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_rise_up? }
    ),
    three_sixty_learning_groups: Field::HasMany.with_options(
      export: false,
      class_name: 'ThreeSixtyLearning::Group',
      scope: -> { ThreeSixtyLearning::Group.where(lifecycle: 'live').order(lms_name: :asc) },
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_three_sixty_learning? }
    ),
    three_sixty_learning_sessions: Field::HasMany.with_options(
      export: false,
      class_name: 'ThreeSixtyLearning::Session',
      scope: -> { ThreeSixtyLearning::Session.where(lifecycle: 'live').order(lms_name: :asc) },
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_three_sixty_learning? }
    ),
    three_sixty_learning_path_sessions: Field::HasMany.with_options(
      export: false,
      class_name: 'ThreeSixtyLearning::PathSession',
      scope: -> { ThreeSixtyLearning::PathSession.where(lifecycle: 'live').order(lms_name: :asc) },
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_three_sixty_learning? }
    ),
    products_three_sixty_learning_path_sessions: Field::HasMany.with_options(
      export: false,
      class_name: 'ThreeSixtyLearning::PathSession',
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_three_sixty_learning? }
    ),
    canvas_instructure_sections: Field::HasMany.with_options(
      export: false,
      class_name: 'CanvasInstructure::Section',
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_canvas_instructure? }
    ),
    # INSERT_NEW_LMS_SESSION_OBJECT
    products_skills: Field::HasMany.with_options(export: false),
    skills: Field::HasMany.with_options(export: false),
    author: Field::BelongsTo,
    open_for_registrations_session_presenter: Field::String.with_options(
      export: false,
      searchable: false,
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_three_sixty_learning? }
    ),
    display_image: Field::Boolean,
    image_cover: Field::ActiveStorage.with_options(
      export: false
      # destroy_url: proc do |_namespace, resource, attachment|
      #   [:image_cover_admin, resource, { attachment_id: attachment.id }]
      # end
    ),
    image_cover_3x1: Field::ActiveStorage.with_options(
      export: false,
      destroy_url: proc do |_namespace, resource, attachment|
        [:image_cover_3x1_admin, resource, { attachment_id: attachment.id }]
      end
    ),
    image_cover_2x1: Field::ActiveStorage.with_options(
      export: false,
      destroy_url: proc do |_namespace, resource, attachment|
        [:image_cover_2x1_admin, resource, { attachment_id: attachment.id }]
      end
    ),
    image_cover_5x2: Field::ActiveStorage.with_options(
      export: false,
      destroy_url: proc do |_namespace, resource, attachment|
        [:image_cover_5x2_admin, resource, { attachment_id: attachment.id }]
      end
    ),
    course_program_pdf: TranslatableActiveStorageField.with_options(
      export: false,
      destroy_url: proc do |_namespace, resource, attachment, locale|
        [:course_program_pdf_admin, resource, { attachment_id: attachment.id, locale: }]
      end
    ),
    allow_registration_request: Field::Boolean,
    show_price_details: Field::Boolean,
    stripe_live_product_id: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.stripe_active? }
    ),
    stripe_test_product_id: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.stripe_active? }
    ),
    stripe_live_price_id: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.stripe_active? }
    ),
    stripe_test_price_id: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.stripe_active? }
    ),
    stripe_product_name: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.stripe_active? }
    ),
    stripe_product_description: Field::Text.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.stripe_active? }
    ),
    paystack_product_name: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_paystack? }
    ),
    paystack_product_description: Field::Text.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_paystack? }
    ),
    paystack_live_product_id: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_paystack? }
    ),
    paystack_test_product_id: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_paystack? }
    ),
    paystack_test_plan_id: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_paystack? }
    ),
    paystack_live_plan_id: Field::String.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.payment_processor_paystack? }
    ),
    learning_item_type: Field::String.with_options(
      export: false,
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.has_lms? }
    ),
    cpf_training_url: Field::String,
    testimonials: Field::HasMany.with_options(export: false),
    default_price_without_tax_cents: MoneyField.with_options(
      code: -> { ActsAsTenant.current_tenant.default_currency_code },
      hide_attribute_if: ->(product) { !(product.acquisition_mode_payment? || product.acquisition_mode_subscription?) },
      css_columns_class: 'sm:col-span-12 md:col-span-6 lg:col-span-3 xl:col-span-2'
    ),
    default_price_with_tax_cents: MoneyField.with_options(
      code: -> { ActsAsTenant.current_tenant.default_currency_code },
      hide_attribute_if: ->(product) { !(product.acquisition_mode_payment? || product.acquisition_mode_subscription?) },
      css_columns_class: 'sm:col-span-12 md:col-span-6 lg:col-span-3 xl:col-span-2'
    ),
    price_tiers: PriceTiersField.with_options(
      display_attribute_if: ->(product) { product.price_tiers_supported? },
      hide_attribute_if: ->(product) { !product.tiered_pricing? }
    ),
    price_cents_currencies: PriceCurrenciesField.with_options(
      display_attribute_if: ->(_product) { ActsAsTenant.current_tenant.multicurrency? },
      hide_attribute_if: lambda { |product|
                           !(product.acquisition_mode_payment? || product.acquisition_mode_subscription?)
                         }
    ),
    publication_status: PublicationStatusField,
    sessions_selection_mode: ImprovedSelectField.with_options(
      collection: Product.present_sessions_selection_modes,
      display_attribute_if: lambda { |_resource|
                              ActsAsTenant.current_tenant.lms_type_three_sixty_learning? || ActsAsTenant.current_tenant.lms_type_rise_up? || ActsAsTenant.current_tenant.lms_type_canvas_instructure?
                            },
      include_blank: I18n.t('activerecord.attributes.product.sessions_selection_modes.not_applicable')
    ),
    display_price_kind: ImprovedSelectField.with_options(
      collection: Product.present_display_price_kinds
    ),
    funding: ImprovedSelectField.with_options(
      collection: Product.present_fundings,
      include_blank: true
    ),
    frequently_asked_questions: Field::HasMany.with_options(
      export: false
    ),
    arguments: Field::HasMany.with_options(
      export: false
    ),
    # talk about it with @did
    recommended_products: Field::HasMany.with_options(
      export: false
      # scope: -> { Product.published_in_all_given_locales(ActsAsTenant.current_tenant.available_language_codes) }
    ),
    acquisition_mode: ImprovedSelectField.with_options(
      collection: Product.present_acquisition_modes
    ),
    meta_description: Field::Mobility::Text,
    headline: Field::Mobility::String,
    payment_url: Field::String,
    description: TrixTranslatableField.with_options(searchable: false),
    prerequisites: TrixTranslatableField.with_options(searchable: false),
    short_description: Field::Mobility::String,
    # best_seller_tag: Field::Boolean,
    goals: TrixTranslatableField,
    og_title: Field::Mobility::String,
    og_description: Field::Mobility::Text,
    seo_title: Field::Mobility::String,
    languages: Field::HasMany.with_options(export: false),
    main_video: Field::Mobility::String,
    yunoo_title: Field::Mobility::String,
    price_recurring_interval: ImprovedSelectField.with_options(
      collection: Product.present_price_recurring_intervals,
      hide_attribute_if: ->(product) { !product.subscription_pricing? }
    ),
    payment_mode: ImprovedSelectField.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.stripe_active? },
      collection: Product.present_payment_modes,
      hide_attribute_if: ->(product) { !product.purchasable? }
    ),
    order: Field::Number,
    invoice_request: Field::Boolean,
    duration_in_minutes: Field::Number.with_options(css_columns_class: 'sm:col-span-12 md:col-span-6 lg:col-span-3 xl:col-span-2'),
    ranking_percentage: Field::Number.with_options(css_columns_class: 'sm:col-span-12 md:col-span-6 lg:col-span-3 xl:col-span-2'),
    catalogs: Field::HasMany.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.catalog_mode_multi? }
    ),
    product_access_period_in_days: Field::Number.with_options(
      display_attribute_if: ->(_resource) { ActsAsTenant.current_tenant.lms_type_rise_up? },
      html_attributes: {
        min: 1,
        step: 1,
        placeholder: 'Leave blank if not applicable' # optional
      }
    ),
    created_at: Field::DateTime.with_options(export: false),
    updated_at: Field::DateTime.with_options(export: false)
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    slug
    publication_status
    acquisition_mode
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = {
    general_informations: %i[
      yunoo_title
      headline
      main_video
      description
      short_description
      author
      duration_in_minutes
      course_program_pdf
    ],
    seo_configuration: %i[
      slug
      seo_title
      og_title
      meta_description
      og_description
    ],
    marketing: %i[
      arguments
      testimonials
      prerequisites
      goals
      skills
      languages
      frequently_asked_questions
      recommended_products
      ranking_percentage
      display_image
      image_cover
      image_cover_3x1
      image_cover_2x1
      image_cover_5x2
    ],
    learning_configuration: %i[
      learning_item
      learning_item
      learning_item_type
      open_for_registrations_session_presenter
      sessions_selection_mode
      rise_up_groups
      three_sixty_learning_groups
      rise_up_sessions
      rise_up_session_groups
      product_access_period_in_days
    ],
    funding_configuration: %i[
      funding
      cpf_training_url
    ],
    registration_configuration: %i[
      quote_request
      invoice_request
      acquisition_mode
      allow_online_payment
      allow_registration_request
    ],
    pricing_configuration: %i[
      acquisition_mode
      show_price_details
      payment_mode
      default_price_without_tax_cents
      default_price_with_tax_cents
      price_cents_currencies
      price_tiers
      display_price_kind
      price_recurring_interval
      payment_url
    ],
    payment_integration: %i[
      stripe_product_name
      stripe_product_description
      stripe_live_product_id
      stripe_test_product_id
      stripe_live_price_id
      stripe_test_price_id
      paystack_test_plan_id
      paystack_live_plan_id
      paystack_live_product_id
      paystack_test_product_id
      paystack_product_name
      paystack_product_description
    ],
    publication_configuration: %i[
      catalogs
      categories_products
      publication_status
    ]
  }.freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = {
    lms_object: %i[learning_item],
    general_informations: %i[
      yunoo_title
      prerequisites
      headline
      main_video
      description
      short_description
      goals
    ],
    seo_configuration: %i[
      seo_title
      og_title
      meta_description
      og_description
    ],
    marketing: %i[
      author
      skills
      languages
      categories
      arguments
      testimonials
      frequently_asked_questions
      image_cover
      course_program_pdf
      recommended_products
      ranking_percentage
      duration_in_minutes
    ],
    learning_configuration: %i[
      sessions_selection_mode
      three_sixty_learning_sessions
      three_sixty_learning_path_sessions
      three_sixty_learning_groups
      rise_up_session_groups
      rise_up_sessions
      rise_up_groups
      canvas_instructure_sections
      product_access_period_in_days
    ],
    funding_configuration: %i[
      funding
      cpf_training_url
    ],
    registration_configuration: %i[
      redirect_to_contact_form_for_registration
      allow_online_payment
      invoice_request
      quote_request
      stripe_product_name
      stripe_product_description
      allow_registration_request
    ],
    pricing_configuration: %i[
      acquisition_mode
      show_price_details
      payment_mode
      default_price_without_tax_cents
      default_price_with_tax_cents
      price_cents_currencies
      price_tiers
      display_price_kind
      price_recurring_interval
      paystack_product_name
      paystack_product_description
    ],
    publication_configuration: %i[
      publication_status
      catalogs
    ]
  }

  # COLLECTION_FILTERS
  # a hash that defines filters that can be used while searching via the search
  # field of the dashboard.
  #
  # For example to add an option to search for open resources by typing "open:"
  # in the search field:
  COLLECTION_FILTERS = {}.freeze

  # Overwrite this method to customize how products are displayed
  # across all pages of the admin dashboard.
  #

  def self.learning_item_scope
    case ActsAsTenant.current_tenant.lms_type
    when 'three_sixty_learning'
      ThreeSixtyLearning::Group.where(lifecycle: 'live').order("lms_data->'name' ASC".arel_sql) +
        ThreeSixtyLearning::Program.where(lifecycle: 'live').order("lms_data->'name' ASC".arel_sql) +
        ThreeSixtyLearning::Path.where(lifecycle: 'live').order("lms_data->'name' ASC".arel_sql)
    when 'rise_up'
      # RiseUp::Group.where(lifecycle: 'live').order("lms_data->'name' ASC".arel_sql) +
      RiseUp::Training.where(lifecycle: 'live').order("lms_data->'name' ASC".arel_sql) +
        RiseUp::TrainingPath.where(lifecycle: 'live').order("lms_data->'name' ASC".arel_sql)
    when 'moodle'
      Moodle::Group.where(lifecycle: 'live').order("lms_data->'name' ASC".arel_sql) +
        Moodle::Course.where(lifecycle: 'live').order("lms_data->'name' ASC".arel_sql) +
        Moodle::Tenant.where(lifecycle: 'live').order("lms_data->'name' ASC".arel_sql)
      # INSERT_NEW_LMS_LEARNING_ITEM_SCOPE
    end
  end

  def display_resource(product)
    product.yunoo_title&.truncate(69)
  end
end
