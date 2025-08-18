# frozen_string_literal: true

# == Schema Information
#
# Table name: accounts
#
#  id                                                                        :bigint           not null, primary key
#  auto_sync                                                                 :boolean          default(FALSE), not null
#  b2b_only                                                                  :boolean          default(FALSE), not null
#  blocked                                                                   :boolean          default(FALSE), not null
#  catalog_mode                                                              :string           default("single"), not null
#  default_catalog_entity                                                    :string           default("product"), not null
#  demo_status                                                               :boolean          default(FALSE), not null
#  domain                                                                    :string           default("yunoo.io")
#  email                                                                     :string
#  end_free_trial_date                                                       :date
#  entity_enabled                                                            :boolean          default(FALSE), not null
#  human_name                                                                :string
#  invoicing_service                                                         :string           default("stripe")
#  last_lms_sync_date                                                        :datetime
#  lms_sync_status                                                           :string           default("never_synced")
#  lms_type                                                                  :string
#  moodle_competencies_activated                                             :boolean          default(TRUE)
#  name                                                                      :string
#  payment_mode                                                              :string           default("test"), not null
#  payment_processor                                                         :string           default("stripe"), not null
#  rise_up_hmac_webhook_signature_secret_ciphertext                          :text
#  rise_up_session_groups_enabled                                            :boolean          default(FALSE)
#  rise_up_session_mode                                                      :string           default("session"), not null
#  riseup_cloud                                                              :string           default("aws")
#  riseup_mode                                                               :string           default("production")
#  self_register                                                             :boolean          default(FALSE), not null
#  sitemap_url                                                               :string
#  status                                                                    :string           default("created")
#  stripe_account_kind                                                       :string           default("connected")
#  stripe_account_mode                                                       :string           default("live")
#  stripe_active                                                             :boolean          default(FALSE), not null
#  stripe_checkout_custom_fields_company_configuration                       :jsonb
#  stripe_checkout_custom_fields_indidividual_configuration                  :jsonb
#  stripe_checkout_phone_number_collection                                   :boolean          default(FALSE)
#  stripe_checkout_ui_mode                                                   :string           default("hosted_page")
#  stripe_invoice_data                                                       :jsonb
#  stripe_payment_data                                                       :jsonb
#  subdomain                                                                 :string
#  subscription_active                                                       :boolean          default(FALSE), not null
#  sync_moodle_tenant                                                        :boolean          default(FALSE), not null
#  yunoo_subscription_model                                                  :string           default("tokens")
#  created_at                                                                :datetime         not null
#  updated_at                                                                :datetime         not null
#  account_owner_id                                                          :integer
#  individual_stripe_customer_portal_configuration_id                        :string
#  rise_up_company_id(ID of the Rise Up company associated with the account) :string
#  yunoo_google_analytics_measurement_id                                     :string
#  yunoo_google_tag_manager_container_id                                     :string
#
# Indexes
#
#  index_accounts_on_account_owner_id      (account_owner_id)
#  index_accounts_on_name                  (name) UNIQUE
#  index_accounts_on_rise_up_company_id    (rise_up_company_id) UNIQUE
#  index_accounts_on_subdomain_and_domain  (subdomain,domain) UNIQUE
#
class Account < ApplicationRecord
  PLANS = %w[
    premium
    essential
    basic
  ].freeze
  MAIN_APP_NAME = 'main_app'
  include MailerHelper
  include Hostable
  include Lms::Resources
  include EditablePageSupport
  include MaglevSupport
  include PaystackValidations
  include Stripe::AccountSupport
  validates :domain, presence: true, format: /\A[a-zA-Z0-9]+[a-zA-Z0-9-._]*[a-zA-Z0-9]+\z/, if: :active_or_domain?
  validates :subdomain, presence: true, format: /\A[a-zA-Z0-9]+[a-zA-Z0-9-._]*[a-zA-Z0-9]+\z/,
                        uniqueness: { scope: :domain }, if: :active_or_subdomain?
  validates :name, presence: true, uniqueness: true, if: :active_or_name?
  validates :email, presence: true, format: Devise.email_regexp, if: :active_or_email?
  validates :riseup_mode, presence: true, inclusion: { in: %w[production preprod] }, if: :lms_type_rise_up?
  validates :riseup_cloud, presence: true, inclusion: { in: %w[aws azure] }, if: :lms_type_rise_up?
  validates :stripe_account_mode, presence: true, inclusion: { in: %w[test live] }, if: :stripe_active?
  validates :stripe_account_kind, presence: true, inclusion: { in: %w[connected express standard standalone] }, if: :stripe_active?
  validates :payment_processor, presence: true, inclusion: { in: %w[stripe paystack] }
  # validates :payment_mode, presence: true, inclusion: { in: %w[test live] }
  validates :lms_type, presence: true, inclusion: { in: %w[yunoo no_lms three_sixty_learning moodle rise_up canvas_instructure] }, allow_nil: true
  validates :catalog_mode, presence: true, inclusion: { in: %w[single multi] }
  validates :default_catalog_entity, presence: true, inclusion: { in: %w[product moodle_course] }
  validates :demo_status, inclusion: { in: [true, false] }
  validates :entity_enabled, inclusion: { in: [true, false] }
  validates :rise_up_company_id, uniqueness: true, allow_nil: true, if: :lms_type_rise_up?

  has_encrypted :rise_up_hmac_webhook_signature_secret

  enum catalog_mode: {
    single: 'single',
    multi: 'multi'
  }, _prefix: :catalog_mode
  
  enum yunoo_subscription_model: {
    tokens: 'tokens',
    subscription: 'subscription'
  }, _prefix: :yunoo_subscription_model

  enum riseup_mode: {
    production: 'production',
    preprod: 'preprod'
  }, _prefix: :riseup_mode

  enum riseup_cloud: {
    aws: 'aws',
    azure: 'azure'
  }, _prefix: :riseup_cloud

  enum lms_sync_status: {
    never_synced: 'never_synced',
    completed: 'completed',
    in_progress: 'in_progress',
    failed: 'failed'
  }, _prefix: :lms_sync_status

  enum rise_up_session_mode: {
    session_group: 'session_group',
    session: 'session'
  }, _prefix: :rise_up_session_mode
  enum lms_type: {
    yunoo: 'yunoo',
    no_lms: 'no_lms',
    three_sixty_learning: 'three_sixty_learning',
    moodle: 'moodle',
    rise_up: 'rise_up',
    canvas_instructure: 'canvas_instructure'
    # INSERT_NEW_ENUM_LMS_TYPE
  }, _prefix: :lms_type
  enum invoicing_service: {
    stripe: 'stripe',
    yunoo: 'yunoo',
    paystack: 'paystack'
  }, _prefix: :invoicing_service
  enum payment_processor: {
    stripe: 'stripe',
    paystack: 'paystack'
  }, _prefix: :payment_processor

  enum status: { pending: 'pending', paid: 'paid', created: 'created', deployed: 'deployed', account_email: 'account_email', subdomain_configuration: 'subdomain_configuration', language_selection: 'language_selection', currency_selection: 'currency_selection', lms_type_selection: 'lms_type_selection' },
       _prefix: :status
  enum payment_mode: { test: 'test', live: 'live' }, _prefix: :payment_mode
  enum default_catalog_entity: {
    product: 'product',
    moodle_course: 'moodle_course'
  }, _prefix: :default_catalog_entity
  store_accessor :payment_config, :first_tier_percentage, :second_tier_percentage, :third_tier_percentage, :fixed_fee
  belongs_to :account_owner, foreign_key: :account_owner_id, class_name: 'AccountOwner', inverse_of: 'ownable_account',
                             optional: true
  has_many :registration_requests, dependent: :destroy
  has_many :accounts_currencies, dependent: :destroy
  has_many :currencies, through: :accounts_currencies
  has_one :global_config, dependent: :destroy
  has_one :app_style, dependent: :destroy
  has_one :shop, dependent: :destroy
  has_many :billing_details, dependent: :destroy
  has_many :categories
  has_many :forced_revocation_links, dependent: :destroy
  has_many :products, dependent: :destroy
  has_many :registration_requests, dependent: :destroy
  has_many :invoices, dependent: :destroy
  has_many :authors, dependent: :destroy
  has_many :skills, dependent: :destroy
  has_many :authors, dependent: :destroy
  has_many :accounts_languages, dependent: :destroy
  has_many :catalogs, dependent: :destroy
  has_many :languages, through: :accounts_languages
  has_many :categories, dependent: :destroy
  has_many :training_budget_transactions, dependent: :destroy
  has_many :rise_up_skills, -> { where(lms_source: 'rise_up') }, class_name: 'Skill'
  has_many :three_sixty_learning_skills, -> { where(lms_source: 'three_sixty_learning') }, class_name: 'Skill'
  has_many :rise_up_groups, class_name: RiseUp::Group.name, dependent: :destroy
  has_many :rise_up_session_groups, class_name: RiseUp::SessionGroup.name, dependent: :destroy
  has_many :rise_up_sessions, class_name: RiseUp::Session.name, dependent: :destroy
  has_many :rise_up_modules, class_name: RiseUp::Module.name, dependent: :destroy
  has_many :rise_up_training_paths, class_name: RiseUp::TrainingPath.name, dependent: :destroy
  has_many :rise_up_trainings, class_name: RiseUp::Training.name, dependent: :destroy
  has_many :rise_up_custom_headers, class_name: RiseUp::CustomHeader.name, dependent: :destroy
  has_many :rise_up_partners, class_name: RiseUp::Partner.name, dependent: :destroy
  has_many :three_sixty_learning_courses, class_name: ThreeSixtyLearning::Course.name, dependent: :destroy
  has_many :three_sixty_learning_sessions, class_name: ThreeSixtyLearning::Session.name, dependent: :destroy
  has_many :three_sixty_learning_group_items, class_name: ThreeSixtyLearning::GroupItem.name, dependent: :destroy
  has_many :three_sixty_learning_groups, class_name: ThreeSixtyLearning::Group.name, dependent: :destroy
  has_many :three_sixty_learning_custom_fields, class_name: ThreeSixtyLearning::CustomField.name, dependent: :destroy
  has_many :three_sixty_learning_paths, class_name: ThreeSixtyLearning::Path.name, dependent: :destroy
  has_many :three_sixty_learning_path_sessions, class_name: ThreeSixtyLearning::PathSession.name, dependent: :destroy
  has_many :three_sixty_learning_programs, class_name: ThreeSixtyLearning::Program.name,
                                           dependent: :destroy
  has_many :moodle_modules, class_name: Moodle::Module.name,
                            dependent: :destroy
  has_many :moodle_courses, class_name: Moodle::Course.name, dependent: :destroy
  has_many :moodle_groups, class_name: Moodle::Group.name, dependent: :destroy
  has_many :canvas_instructure_courses, class_name: CanvasInstructure::Course.name, dependent: :destroy
  has_many :canvas_instructure_modules, class_name: CanvasInstructure::Module.name, dependent: :destroy
  has_many :canvas_instructure_sections, class_name: CanvasInstructure::Section.name,
                                         dependent: :destroy
  # INSERT_NEW_LMS_MODEL
  has_many :arguments, dependent: :destroy
  has_many :stripe_events, dependent: :destroy
  has_many :organization_credits, dependent: :destroy
  has_many :paystack_events, dependent: :destroy
  has_many :payment_transactions, dependent: :destroy
  has_many :organizations, dependent: :destroy
  has_many :products_testimonials, dependent: :destroy
  has_many :testimonials, dependent: :destroy
  has_many :frequently_asked_questions, dependent: :destroy
  has_many :app_options_subscriptions, dependent: :destroy
  has_many :app_options, through: :app_options_subscriptions
  has_many :registrations, dependent: :destroy
  has_many :pages, dependent: :destroy
  has_many :editable_fields, dependent: :destroy
  has_many :users, dependent: :destroy
  has_many :customers, dependent: :destroy
  has_many :managers, dependent: :destroy
  has_many :published_products, -> { published_in_any_locale }, class_name: 'Product'
  has_many :entities, dependent: :destroy
  has_many :entities_products, dependent: :destroy
  has_many :yunoo_custom_field_values, class_name: 'Yunoo::CustomFieldValue', dependent: :destroy
  has_many :yunoo_custom_field_definitions, class_name: 'Yunoo::CustomFieldDefinition', dependent: :destroy
  delegate :app_logo, to: :app_style
  scope :auto_sync, -> { where(auto_sync: true) }
  delegate :lms_client, :stripe_account, :maintenance_mode, :maintenance_message, :backoffice_language,
           :google_tag_manager_container_id, :send_customer_confirmation_email,
           :active_languages_filter, :active_skills_filter, :active_checkout_types_filter, :active_duration_filter,
           :three_sixty_learning_company_id, :three_sixty_learning_sso_secret, :three_sixty_learning_api_key, :active_fundings_filter,
           :email_recipients, :email_recipients_list, :support_phone_number, :support_email, :moodle_lms_base_url, :three_sixty_learning_base_url, :moodle_api_key,
           :canvas_instructure_base_url, :rise_up_private_api_key, :rise_up_public_api_key, :rise_up_base_url, :rise_up_sso_secret, :activate_authors_module,
           :active_google_login, :active_facebook_login, :google_map_api_key, :bank_details,
           :timezone, :human_timezone, :bic, :iban, :bank_account_name, :canvas_api_access_token, :root_redirect_url, :enable_contact_page, :test_stripe_webhook_signature, :live_stripe_webhook_signature,
           :active_entities_filter, :email_notifications_activated, :stripe_checkout_allow_promo_code, :active_categories_filter,
           to: :global_config

  after_save :reset_cache

  def default_catalog
    catalogs.where(account_id: id).find_by(is_default: true)
  end

  def active?
    status_created? || status_deployed? || status_paid?
  end

  def active_or_domain?
    status.include?('domain') || active?
  end

  def active_or_subdomain?
    status.include?('subdomain') || active?
  end

  def active_or_name?
    status.include?('name') || active?
  end

  def active_or_email?
    status.include?('email') || active?
  end

  def remaining_free_trials_days
    return 0 unless end_free_trial_date.present?

    (end_free_trial_date - Time.zone.now.to_date).to_i
  end

  def within_free_trial_period?
    return false unless end_free_trial_date.present?

    Date.today < end_free_trial_date
  end

  def has_language?(language_code)
    codes_to_check = [language_code, language_code.split('-').first]
    codes_to_check.any? { |code| available_languages_codes.include?(code) }
  end

  def has_lms?
    lms_type != 'no_lms'
  end

  def has_lms_not_yunoo?
    lms_type != 'no_lms' && lms_type != 'yunoo'
  end

  def default_language_code=(code)
    set_default_language(code)
  end

  def default_currency_code=(code)
    set_default_currency(code)
  end

  # Method to set the default language
  def set_default_language(language_code)
    # Find or initialize the language
    language = Language.find_by(code: language_code)

    # Clear existing default
    accounts_languages.update_all(is_default: false)

    # Find or create the accounts_language association
    account_language = accounts_languages.find_or_initialize_by(language:)
    account_language.is_default = true
    account_language.save
  end

  # Method to set the default language
  def set_default_currency(currency_code)
    # Find or initialize the currency
    currency = Currency.find_by(code: currency_code)

    # Clear existing default
    accounts_currencies.update_all(default: false)

    # Find or create the accounts_currency association
    account_currency = accounts_currencies.find_or_initialize_by(currency:)
    account_currency.default = true
    account_currency.save
  end

  def default_language_code
    default_language&.code
  end

  def alternate_currencies
    currencies.where.not(code: default_currency_code)
  end

  def currencies_codes
    currencies.pluck(:code)
  end

  def alternate_currencies_codes
    alternate_currencies.pluck(:code)
  end

  def present_alternate_currencies_codes
    alternate_currencies_codes.join(',')
  end

  def alternate_languages
    languages.where.not(code: default_language_code)
  end

  def alternate_languages_codes
    alternate_languages.pluck(:code)
  end

  def present_alternate_languages_codes
    alternate_languages_codes.join(',')
  end

  alias available_languages languages
  alias default_locale default_language_code

  def available_languages_codes
    available_languages.pluck(:code)
  end

  def alternate_languages
    available_languages.reject { |language| language.code == default_language_code }
  end

  def alternate_languages_codes
    alternate_languages.pluck(:code)
  end

  def default_language
    accounts_languages.find_by(is_default: true)&.language
  end

  def variant
    name.downcase.parameterize(separator: '_')
  end

  # TODO: remove plans
  PLANS.each do |plan|
    define_method("is_#{plan}?") do
      active_plan.name == plan
    end
  end

  def default_currency
    accounts_currencies.find_by(default: true)&.currency
  end

  def default_currency_code
    default_currency&.code
  end

  def currency_codes
    currencies.pluck(:code)
  end

  def yunoo_invoicing_active?
    global_config.billing_details_send_invoice_after_checkout && invoicing_service_yunoo?
  end

  def has_enterprise_features
    app_options.pluck(:name).include?('enterprise')
  end
  
  def b2b_only?
    b2b_only && has_enterprise_features
  end

  def b2c_only?
    !has_enterprise_features
  end

  def b2c_and_b2b?
    !b2b_only? && has_enterprise_features
  end
  
  def should_display_cart?
    published_products.acquisition_mode_payment.any?
  end

  def account_owner_email
    account_owner.email
  end

  def base_account?
    name == Account::MAIN_APP_NAME
  end

  def sync_with_lms
    ImportLmsResourcesJob.perform_later(id)
  end

  def moodle_credentials_present?
    moodle_api_key.present?
  end

  def three_sixty_credentials_present?
    global_config.three_sixty_learning_api_key.present? && global_config.three_sixty_learning_company_id.present?
  end

  def rise_up_credentials_present?
    global_config.rise_up_public_api_key.present? && global_config.rise_up_private_api_key.present?
  end

  # INSERT_NEW_LMS_CREDENTIALS_METHOD
  def canvas_instructure_credentials_present?
    global_config.canvas_api_access_token
  end

  def lms_credentials_present?
    case lms_type
    when 'moodle'
      moodle_credentials_present?
    when 'three_sixty_learning'
      three_sixty_credentials_present?
    when 'rise_up'
      rise_up_credentials_present?
    when 'canvas_instructure'
      canvas_instructure_credentials_present?
      # INSERT_NEW_LMS_CREDENTIALS
    end
  end

  def sso_active?
    case lms_type
    when 'moodle'
      global_config.moodle_jwt_private_key_pem.present?
    when 'three_sixty_learning'
      global_config.three_sixty_learning_sso_secret.present? &&
        global_config.three_sixty_learning_base_url.present?
    when 'rise_up'
      global_config.rise_up_sso_secret.present? &&
        global_config.rise_up_base_url.present?
      # INSERT_NEW_LMS_SSO_ACTIVE
    when 'canvas_instructure'
      global_config.canvas_instructure_base_url.present?
    end
  end

  def add_enterprise_option
    enterprise_option = AppOption.find_by_name('enterprise')
    AppOptionsSubscription.create(
      account: self,
      app_option: enterprise_option
    )
  end

  def stripe_active?
    stripe_active && payment_processor_stripe?
  end

  def lms_class
    LearningManagementSystems.lms_type.classify.constantize
  end

  def stripe_platform_test_secret_key?
    return true if stripe_account_mode_test?

    payment_mode_test?
  end

  def stripe_platform_live_secret_key?
    return false if stripe_account_mode_test?

    payment_mode_live?
  end

  def demo?
    %w[Demo riseup-demo edunao].include?(name) || demo_status
  end

  def active_plan
    plans_subscriptions.active&.first&.plan
  end

  def multicurrency?
    currencies.count > 1
  end

  def multilingual?
    alternate_languages.any?
  end

  def payment_processor_active?
    (payment_processor_stripe? && stripe_active) || (payment_processor_paystack? && paystack_active)
  end

  # add as attribute to account
  def paystack_active
    payment_processor_paystack?
  end

  def invoice_payable_online?
    invoicing_service_stripe? || invoicing_service_paystack?
  end

  def stripe_checkout_custom_fields_enabled?
    stripe_checkout_custom_fields_indidividual_configuration.present? ||
      stripe_checkout_custom_fields_company_configuration.present?
  end

  def t(key, **options)
    locale      = options.delete(:locale) || I18n.locale
    account_key = key
    # check for e.g. "acme_corp.welcome_html"
    if I18n.exists?(account_key, locale: locale, scope: name)
      I18n.t(account_key, **options.merge(scope: name, locale: locale))
    else
      I18n.t(key, **options.merge(locale: locale))
    end
  end

  private

  def reset_cache
    Rails.cache.delete_matched("*accounts/#{id}*")
  end
end
