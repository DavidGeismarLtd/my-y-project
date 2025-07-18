# == Schema Information
#
# Table name: products
#
#  id                                         :bigint           not null, primary key
#  acquisition_mode                           :string           default("payment")
#  activation_date                            :datetime
#  allow_online_payment                       :boolean          default(FALSE), not null
#  allow_registration_on_rise_up_waiting_list :boolean          default(FALSE), not null
#  allow_registration_request                 :boolean          default(FALSE), not null
#  allow_registration_to_rise_up_waiting_list :boolean          default(FALSE), not null
#  cpf_training_url                           :string
#  default_price_with_tax_cents               :integer          default(0)
#  default_price_without_tax_cents            :integer          default(0)
#  display_image                              :boolean          default(TRUE), not null
#  display_price_kind                         :string           default("price_without_tax")
#  display_price_with_tax                     :boolean          default(FALSE)
#  display_price_without_tax                  :boolean          default(FALSE)
#  duration_in_minutes                        :integer          default(0)
#  funding                                    :string
#  invoice_request                            :boolean          default(FALSE)
#  is_published                               :boolean          default(FALSE), not null
#  learning_item_type                         :string
#  payment_mode                               :string           default("test")
#  paystack_product_description               :string
#  paystack_product_name                      :string
#  position                                   :integer
#  price_cents_currencies                     :jsonb
#  price_recurring_interval                   :string
#  price_tiers                                :jsonb
#  product_access_period_in_days              :integer
#  publication_status                         :jsonb
#  quote_request                              :boolean          default(FALSE), not null
#  ranking_percentage                         :integer
#  redirect_to_contact_form_for_registration  :boolean          default(FALSE), not null
#  sessions_selection_mode                    :string
#  show_learning_item_content                 :boolean          default(TRUE), not null
#  show_price_details                         :boolean          default(TRUE), not null
#  slug                                       :string
#  stripe_product_description                 :string
#  stripe_product_name                        :string
#  created_at                                 :datetime         not null
#  updated_at                                 :datetime         not null
#  account_id                                 :bigint           not null
#  author_id                                  :bigint
#  learning_item_id                           :integer
#  paystack_live_plan_id                      :string
#  paystack_live_product_id                   :string
#  paystack_test_plan_id                      :string
#  paystack_test_product_id                   :string
#  stripe_live_price_id                       :string
#  stripe_live_product_id                     :string
#  stripe_test_price_id                       :string
#  stripe_test_product_id                     :string
#
# Indexes
#
#  index_products_on_account_id           (account_id)
#  index_products_on_author_id            (author_id)
#  index_products_on_slug_and_account_id  (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (author_id => authors.id)
#

# TO DO add validation
# if stripe invoicing system you are not allowed to request_for_invoice
# 
class Product < ApplicationRecord
  include ProductRecommendationsSupport
  include MulticurrencySupport
  include PriceTiersSupport
  include ProductImageSupport
  include AssociatedGroupsSupport
  include ThreeSixtyLearning::ProductRepository
  include Moodle::ProductRepository
  include RiseUp::ProductRepository
  include Moodle::ProductRepository
  include CanvasInstructure::ProductRepository
  # INSERT_NEW_LMS_REPOSITORY
  include ProductRepository
  include Argumentable
  include MoneyRails::ActionViewExtension
  include CacheSupport
  include PublishableSupport
  include ProductInformationsSupport
  include SeoSupport
  include Learnable
  # those next two should be merged
  include StripeProductSupport
  include PaystackProductSupport
  include ProductGtmSupport
  include Tenantable
  DEFAULT_IMG_BANNER= 'https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'.freeze
  DEFAULT_IMG_COVER = 'https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'.freeze
  PAYSTACK_SUPPORTED_ACQUISITION_MODES = %w[no_payment free payment subscription].freeze
  STRIPE_SUPPORTED_ACQUISITION_MODES = %w[no_payment free payment subscription tiered_with_subscription tiered].freeze
  DISPLAYABLE_SESSION_TYPES = %w[display_sessions_with_future_end_date display_sessions_with_future_start_date custom].freeze
  PURCHASABLE_MODES = %w[payment subscription tiered tiered_with_subscription].freeze
  attr_accessor :valid_credits_count

  present_select_options(
    :funding,
    :sessions_selection_mode,
    :display_price_kind,
    :acquisition_mode,
    :price_recurring_interval,
    :payment_mode,
    :publication_status
  )


  after_create :add_to_default_catalog_if_single_mode


  monetize :default_price_with_tax_cents, allow_nil: true
  monetize :default_price_without_tax_cents, allow_nil: true
  validates :price_recurring_interval, presence: true, if: :subscription_pricing?
  validate :at_least_one_tier, if: :tiered_pricing?
  # stripe doesnt support invoice generation for subscription type prices
  validate :no_invoice_request_and_subscription_pricing
  validates :product_access_period_in_days,   numericality: {
    only_integer: true,
    greater_than_or_equal_to: 1,
    allow_nil: true
  }
  validate :activation_date_in_future, if: -> { activation_date.present? } 
  validates :sessions_selection_mode,
            inclusion: { in: [nil, 'automatic_earliest_start_date_with_future_end_date',
                              'automatic_next_earliest_future_start_date', 'display_sessions_with_future_end_date', 'display_sessions_with_future_start_date', 'custom'] }
  validates_with Moodle::SessionsSelectionModeValidator, if: -> { account.lms_type == 'moodle' }
  validates_with ThreeSixtyLearning::SessionsSelectionModeValidator, if: lambda {
                                                                           account.lms_type == 'three_sixty_learning'
                                                                         }
  validates_with RiseUp::SessionsSelectionModeValidator, if: -> { account.lms_type == 'rise_up' }

  validates :default_price_with_tax, numericality: { greater_than_or_equal_to: 0 }, if: :non_tiered_purchasable?
  validates :default_price_without_tax, numericality: { greater_than: 0 }, if: :non_tiered_purchasable?
  validates_numericality_of :duration_in_minutes, greater_than_or_equal_to: 0,
                                                  alow_blank: true

  scope :ordered, -> {
    order(Arel.sql('CASE WHEN products.position IS NULL THEN 1 ELSE 0 END, products.position ASC'))
  }

  scope :recent_first, -> {
    order(created_at: :desc)
  }
  
  has_many :tickets, dependent: :nullify
  # TODO: this should be better named to make a distinction
  # between custom product display sessions or path sessions
  # and learning_item association and session that can go through the learning_item association
  has_many :rise_up_products_session_groups, dependent: :destroy, class_name: 'RiseUp::ProductsSessionGroup'
  has_many :rise_up_session_groups, through: :rise_up_products_session_groups, class_name: 'RiseUp::SessionGroup',
                                    source: :session_group
  has_many :rise_up_products_sessions, dependent: :destroy, class_name: 'RiseUp::ProductsSession'

  has_many :rise_up_sessions, through: :rise_up_products_sessions, class_name: 'RiseUp::Session',
                              source: :rise_up_session

  has_many :three_sixty_learning_products_sessions, dependent: :destroy,
                                                    class_name: 'ThreeSixtyLearning::ProductsSession'
  has_many :three_sixty_learning_sessions, through: :three_sixty_learning_products_sessions, source: 'session',
                                           class_name: 'ThreeSixtyLearning::Session'
  has_many :three_sixty_learning_products_path_sessions, dependent: :destroy,
                                                         class_name: 'ThreeSixtyLearning::ProductsPathSession'
  has_many :three_sixty_learning_path_sessions, through: :three_sixty_learning_products_path_sessions,
                                                source: 'path_session', class_name: 'ThreeSixtyLearning::PathSession'

  has_many :canvas_instructure_products_sections, dependent: :destroy,
                                                  class_name: 'CanvasInstructure::ProductsSection'
  has_many :canvas_instructure_sections, through: :canvas_instructure_products_sections,
                                         source: 'section', class_name: 'CanvasInstructure::Section'
  # INSERT_NEW_LMS_SESSION_OBJECT_ASSOCIATION
  has_many :three_sixty_learning_steps, through: :three_sixty_learning_products_paths,
                                        source: 'path', class_name: 'ThreeSixtyLearning::Step'

  has_many :products_skills, dependent: :destroy
  has_many :skills, through: :products_skills, class_name: 'Skill'

  has_many :catalogs_products, dependent: :destroy
  has_many :catalogs, through: :catalogs_products

  has_many :categories_products, dependent: :destroy
  has_many :categories, through: :categories_products
  has_many :line_items, dependent: :nullify
  has_many :frequently_asked_questions_products, dependent: :destroy
  has_many :frequently_asked_questions, through: :frequently_asked_questions_products
  has_many :registrations, dependent: :nullify
  has_many :languages_products, dependent: :destroy
  has_many :languages, through: :languages_products
  has_many :entities_products, dependent: :destroy
  has_many :entities, through: :entities_products
  has_many :products_testimonials, dependent: :destroy
  has_many :organization_credits, dependent: :destroy
  has_many :testimonials, through: :products_testimonials
  belongs_to :author, optional: true
  enum acquisition_mode: { no_payment: 'no_payment', payment: 'payment', subscription: 'subscription', free: 'free', tiered_with_subscription: 'tiered_with_subscription', tiered: 'tiered' },
       _prefix: :acquisition_mode
  enum display_price_kind: { price_without_tax: 'price_without_tax', price_with_tax: 'price_with_tax' },
       _prefix: :display_price_kind
  enum price_recurring_interval: { day: 'day', week: 'week', month: 'month', year: 'year' },
       _prefix: :price_recurring_interval

  # change to payment_processor_payment_mode
  enum payment_mode: { test: 'test', live: 'live' },
       _prefix: :payment_mode
  enum sessions_selection_mode: {
    automatic_earliest_start_date_with_future_end_date: 'automatic_earliest_start_date_with_future_end_date',
    automatic_next_earliest_future_start_date: 'automatic_next_earliest_future_start_date',
    display_sessions_with_future_end_date: 'display_sessions_with_future_end_date',
    display_sessions_with_future_start_date: 'display_sessions_with_future_start_date',
    custom: 'custom'
  }, _prefix: :sessions_selection_mode
  enum funding: { cpf: 'cpf' }, _prefix: :funding

  scope :with_programs_with_future_end_date_sessions, lambda {
                                                        joins(three_sixty_learning_program: :future_end_date_sessions)
                                                      }
  scope :with_paths_with_future_end_date_sessions, -> { joins(three_sixty_learning_path: :future_end_date_sessions) }

  scope :allow_online_payment, -> { where(allow_online_payment: true) }
  scope :available_for_invoicing, lambda { |invoicing_service|
    case invoicing_service
    when 'stripe'
      with_stripe_data.published_in_current_locale
    else
      published_in_current_locale
    end
  }

  scope :funded, -> { where.not(funding: nil) }
  scope :with_paths_or_programs_with_future_end_date_sessions, lambda {
    where(id: ::Product.with_programs_with_future_end_date_sessions.pluck(:id))
      .or(
        ::Product.where(id: ::Product.with_paths_with_future_end_date_sessions.pluck(:id))
      ).distinct
  }
  scope :from_auto_sync_accounts, -> { joins(:account).where(account: { auto_sync: true }) }
  scope :ordered_by_language, lambda { |lang|
    left_outer_joins(languages_products: :language).order(Arel.sql("languages.code = '#{lang}' DESC"))
  }
  scope :with_stripe_data, lambda {
                             where.not(stripe_live_product_id: nil, stripe_test_product_id: nil, stripe_live_price_id: nil, stripe_test_price_id: nil)
                           }

  after_commit :reset_cache

  def self.present_acquisition_modes_based_on_payment_processor(account)
    supported_modes =
      case account&.payment_processor
      when 'paystack'
        PAYSTACK_SUPPORTED_ACQUISITION_MODES
      when 'stripe'
        STRIPE_SUPPORTED_ACQUISITION_MODES
      else
        [] # Handle the case when there's an unsupported payment processor
      end

    # Filter the acquisition modes to only include supported ones
    present_acquisition_modes.select { |mode| supported_modes.include?(mode.instance_variable_get(:@key)) }
  end

  def self.translatable_attachement_attributes
    %w[course_program_pdf]
  end

  def sessions
    case account.lms_type
    when 'rise_up'
      rise_up_sessions
    when 'three_sixty_learning'
      return three_sixty_learning_sessions if learning_item.is_a?(ThreeSixtyLearning::Program)
      return three_sixty_learning_path_sessions if learning_item.is_a?(ThreeSixtyLearning::Path)

      []
    end
  end

  def payment_link
    # access routes from models
    Rails.application.routes.url_helpers.direct_checkouts_path(
      checkout: { product_id: id, learning_item_global_id: }
    )
  end

  def registration_form_url
    Rails.application.routes.url_helpers.registration_requests_path(
      product_id: id,
      subdomain: account.subdomain,
      host: account.domain,
      protocol: Rails.env.production? ? 'https' : 'http',
      port: Rails.env.production? ? nil : 3000
    )
  end

  def payment_url
    Rails.application.routes.url_helpers.direct_checkouts_url(
      checkout: { product_id: id, learning_item_global_id: },
      subdomain: account.subdomain,
      host: account.domain,
      protocol: Rails.env.production? ? 'https' : 'http',
      port: Rails.env.production? ? nil : 3000
    )
  end

  def subscription_pricing?
    acquisition_mode_subscription? || acquisition_mode_tiered_with_subscription?
  end

  def tiered_pricing?
    acquisition_mode_tiered_with_subscription? || acquisition_mode_tiered?
  end

  def max_quantity
    if tiered_pricing?
      return Float::INFINITY if price_tiers.empty?

      max_tiers = price_tiers.select { |tier| tier[:max].nil? }
      return Float::INFINITY unless max_tiers.empty?

      valid_tiers = price_tiers.reject { |tier| tier[:max].nil? }
      max_tier = valid_tiers.max_by { |tier| tier[:max] }
      max_tier[:max]
    else
      Float::INFINITY
    end
  end

  # in three_sixty_learning we need a session to add the user
  def has_registrable_learning_item?
    return false if learning_item.nil?

    return available_sessions.present? if learning_item.sessionable? && learning_item.is_three_sixty_learning?

    learning_item.present?
  end

  def self.show_page_associations
    [
      { image_cover_attachment: :blob },
      {
        author: [
          { avatar_attachment: :blob },
          :string_translations
        ]
      },
      # { arguments: :string_translations },
      { testimonials: [:string_translations, :text_translations, { image_attachment: :blob }] },
      { frequently_asked_questions: %i[string_translations text_translations] },
      { skills: :string_translations },
      :languages,
      :string_translations
    ]
  end

  def self.index_page_associations
    [
      :learning_item,
      :string_translations,
      :image_cover_5x2_attachment,
      { image_cover_attachment: :blob },
      :languages,
      { skills: :string_translations },
      { author: [
        { avatar_attachment: :blob },
        :string_translations
      ] }
    ]
  end

  def self.avg_product_price_listed
    published_in_any_locale.pluck(:default_price_without_tax_cents).compact.reduce(:+) / published_in_any_language.pluck(:default_price_without_tax_cents).compact.count
  end

  def learning_item_global_id
    case learning_item_type
    when 'ThreeSixtyLearning::Program', 'ThreeSixtyLearning::Path'
      next_open_for_registrations_session&.to_global_id&.to_s
    when 'ThreeSixtyLearning::Group', 'Moodle::Course', 'Yunoo::Path', 'Yunoo::Course', 'Moodle::Tenant', 'CanvasInstructure::Course'
      learning_item.to_global_id.to_s
    when 'RiseUp::Training', 'RiseUp::Group', 'RiseUp::TrainingPath'
      if next_open_for_registrations_session
        next_open_for_registrations_session&.to_global_id&.to_s
      else
        learning_item.to_global_id.to_s
      end
    end
  end

  def languages_as_text
    languages.map do |language|
      I18n.t("languages.#{language.code.downcase}")
    end.join(', ')
  end

  def available_sessions
    return [] if learning_item.nil?

    return [] if !learning_item.sessionable? || account.lms_type_moodle?

    LmsType.namespace_for(account.lms_type)::FetchAvailableSessionsForProduct.call(product: self)
  end

  def purchasable?
    PURCHASABLE_MODES.include?(acquisition_mode)
  end

  def non_tiered_purchasable?
    %w[payment subscription].include?(acquisition_mode)
  end

  def session_selection_mode_applicable?
    case account&.lms_type
    when 'three_sixty_learning'
      learning_item.sessionable?
    else
      false
    end
  end

  # RAW SQL IF THIS DOESNT WORK
  def unpublish!
    new_publication_status = {}
    account.available_languages_codes.each do |lang|
      new_publication_status[lang] = false
    end
    update(
      publication_status: new_publication_status
    )
  end

  def self.sum_price_without_tax(products)
    products.reduce(0) do |total, product|
      product_cost = 0
      product_cost = product.default_price_without_tax_cents unless product.acquisition_mode_free?
      total + product_cost
    end
  end

  def next_open_for_registrations_session
    @next_open_for_registrations_session ||= available_sessions&.first
  end

  def sessions_selection_mode_automatic?
    sessions_selection_mode_automatic_earliest_start_date_with_future_end_date? ||
      sessions_selection_mode_automatic_next_earliest_future_start_date?
  end

  def categories_for_gtm
    skill_names = skills.map { |skill| skill.slug.truncate(20) }.compact.join(', ')
    category_names = categories.map { |category| category.slug }.join(', ')
    "#{skill_names}, #{category_names}"
  end

  def open_for_registrations_session_presenter
    if learning_item&.sessionable? && sessions_selection_mode_automatic?
      unless next_open_for_registrations_session
        return I18n.t('activerecord.attributes.program.no_available_open_session')
      end

      next_open_for_registrations_session.yunoo_title
    else
      'NOT APPLICABLE'
    end
  end

  def duration?
    duration_in_minutes.positive?
  end

  def default_display_price_cents
    return default_price_without_tax_cents if display_price_kind == 'price_without_tax'

    default_price_with_tax_cents
  end

  def default_price_without_tax
    Money.from_cents(default_price_without_tax_cents, account.default_currency.code)
  end

  def default_price_with_tax
    Money.from_cents(default_price_with_tax_cents, account.default_currency.code)
  end

  def default_display_price
    return default_price_without_tax if display_price_kind == 'price_without_tax'

    default_price_with_tax
  end

  def registrable?
    !unregistrable?
  end

  def unregistrable?
    return false if redirect_to_contact_form_for_registration

    return true if learning_item.nil?

    case account.lms_type
    when 'three_sixty_learning'
      learning_item.sessionable? && available_sessions.empty?
    else
      false
    end
  end

  def price_in_currency(currency_code)
    FetchDisplayPriceService.call(self, currency_code)
  end

  def maglev_label
    yunoo_title
  end

  def maglev_image
    image_cover_url_with_fallbacks
  end

  def self.maglev_fetch_products(site:, keyword:, max_items:)
    Mobility.with_locale(ActsAsTenant.current_tenant.default_language_code) do
      ActsAsTenant.current_tenant.products.i18n do
        yunoo_title.matches("%#{keyword}%")
      end.limit(max_items)
    end
  end

  def to_param
    # the expression (id && id.to_s) is the original active record implementation
    ::FriendlyId::Disabler.disabled? ? id&.to_s : super
  end


  def should_display_sessions?
    DISPLAYABLE_SESSION_TYPES.include?(sessions_selection_mode) && learning_item&.sessionable?
  end
  private


  def add_to_default_catalog_if_single_mode
    if account.catalog_mode_single?
      default_catalog = account.default_catalog
      if default_catalog
        CatalogsProduct.create!(
          catalog: default_catalog, product: self,
          account: account
        )
      end
    end
  end

  def no_invoice_request_and_subscription_pricing
    return unless invoice_request && subscription_pricing?

    errors.add(:invoice_request, :conflict_with_subscription_pricing)
  end

  def activation_date_in_future
    return unless activation_date < Time.zone.today

    errors.add(:activation_date, :must_be_in_future)
  end

  def reset_cache
    retry_count = 0
    max_retries = 3
    begin
      Rails.cache.delete_matched("*products/#{id}*")
      Rails.cache.delete_matched("*product_id=#{id}/*")
      Rails.cache.delete_matched("*accounts/#{account_id}*filter_product*")
      # Clear cache for all catalogs this product belongs to, regardless of locale
      catalog_ids = catalogs.pluck(:id)
      return if catalog_ids.empty?

      catalog_ids.each do |id|
        Rails.cache.delete_matched("*catalogs/#{id}*")
      end
    rescue Redis::ConnectionError => e
      retry_count += 1
      raise e unless retry_count <= max_retries

      sleep(1) # Optional: wait a moment before retrying
      retry
    end
  end

  def at_least_one_tier
    return unless price_tiers.empty?

    errors.add(:price_tiers, 'must have at least one tier')
  end
end
