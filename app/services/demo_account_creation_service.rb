%w[
  testimonial
  frequently_asked_question
  billing_detail
  product
  argument
].each do |resource|
  require Rails.root.join('spec', 'factories', "#{resource}.rb")
end

class DemoAccountCreationService < ApplicationService
  STAGING_STRIPE_ACCOUNT = {
    'id' => 'acct_1IsyEcKKjaxwtHS6',
    'type' => 'standard',
    'email' => 'dageismar+test-stripe-staging-7@gmail.com',
    'object' => 'account',
    'country' => 'FR',
    'created' => 1_621_464_686,
    'metadata' => {},
    'settings' => {
      'payouts' => {
        'schedule' => {
          'interval' => 'daily', 'delay_days' => 7
        }, 'statement_descriptor' => nil, 'debit_negative_balances' => true
      }, 'branding' => {
        'icon' => nil, 'logo' => nil, 'primary_color' => nil, 'secondary_color' => nil
      }, 'payments' => {
        'statement_descriptor' => nil, 'statement_descriptor_kana' => nil, 'statement_descriptor_kanji' => nil
      }, 'dashboard' => {
        'timezone' => 'Etc/UTC', 'display_name' => nil
      }, 'card_issuing' => {
        'tos_acceptance' => {
          'ip' => nil, 'date' => nil
        }
      }, 'card_payments' => {
        'decline_on' => {
          'avs_failure' => false, 'cvc_failure' => true
        }, 'statement_descriptor_prefix' => nil
      }, 'bacs_debit_payments' => {}, 'sepa_debit_payments' => {}
    },
    'capabilities' => {},
    'requirements' => {
      'errors' => [], 'past_due' => ['external_account', 'tos_acceptance.date',
                                     'tos_acceptance.ip'], 'currently_due' => ['business_profile.product_description', 'business_profile.support_phone', 'business_profile.url', 'email', 'external_account', 'tos_acceptance.date', 'tos_acceptance.ip'], 'eventually_due' => ['business_profile.product_description', 'business_profile.support_phone', 'business_profile.url', 'email', 'external_account', 'tos_acceptance.date', 'tos_acceptance.ip'], 'disabled_reason' => 'requirements.past_due', 'current_deadline' => nil, 'pending_verification' => []
    },
    'business_type' => nil,
    'tos_acceptance' => {
      'ip' => nil, 'date' => nil, 'user_agent' => nil
    },
    'charges_enabled' => false,
    'payouts_enabled' => false,
    'business_profile' => {
      'mcc' => nil, 'url' => nil, 'name' => nil, 'support_url' => nil, 'support_email' => nil, 'support_phone' => nil, 'support_address' => nil, 'product_description' => nil
    },
    'default_currency' => 'eur',
    'details_submitted' => false,
    'external_accounts' => {
      'url' => '/v1/accounts/acct_1IsyEcKKjaxwtHS6/external_accounts', 'data' => [], 'object' => 'list', 'has_more' => false, 'total_count' => 0
    }
  }
  attr_accessor :subdomain, :account_owner_email, :default_language, :lms_type, :enterprise_features

  include Rails.application.routes.url_helpers
  def initialize(subdomain:, account_owner_email:, default_locale:, lms_type:, enterprise_features:)
    self.subdomain = subdomain
    self.account_owner_email = account_owner_email
    self.default_language = default_locale
    self.lms_type = lms_type
    self.enterprise_features = enterprise_features
  end

  def perform
    ActiveRecord::Base.transaction do
      @account = Account.new(
        subdomain:,
        domain: ENV.fetch('APP_DOMAIN', nil),
        email: account_owner_email,
        name: subdomain,
        human_name: subdomain,
        lms_type:
      )
      @account.save!
      create_account_dependencies
      add_enterprise_features if enterprise_features
      seed_account
    end
  end

  private

  def add_enterprise_features
    enterprise_feature = AppOption.find_by_name('enterprise')
    @account.create_app_option_subscriptions(app_option: enterprise_feature)
  end

  def create_account_dependencies
    account_owner = AccountOwner.new(
      email: account_owner_email,
      account: @account
    )
    account_owner.save(validate: false)
    @account.update!(account_owner_id: account_owner.id)
    @account.create_global_config!(
      learning_company_id: ENV.fetch('DEMO_LEARNING_COMPANY_ID', nil),
      learning_api_key: ENV.fetch('DEMO_LEARNING_API_KEY', nil),
      learning_sso_secret: ENV.fetch('DEMO_LEARNING_SSO_SECRET', nil),
      moodle_api_key: ENV.fetch('DEMO_MOODLE_API_KEY', nil),
      moodle_lms_base_url: ENV.fetch('DEMO_MOODLE_LMS_BASE_URL', nil),
      lms_base_url: ENV.fetch('DEMO_LMS_BASE_URL', nil),
      stripe_account: STAGING_STRIPE_ACCOUNT,
      default_locale: @default_language
    )
    GlobalConfigsLanguage.create(
      language: Language.find_by(code: @default_language),
      global_config: @account.global_config
    )
    @account.create_app_style
    @account.create_shop!(
      currency: 'EUR'
    )
    @account.create_page_and_fields
    @account.account_owner.invite!
    @account.update(status: 'deployed')
  end

  def seed_account
    create_billing_detail
    create_manager
    sync_with_lms
    create_testimonials
    create_arguments
    create_faqs
    create_published_products
    update_authors
  end

  def create_manager
    m = Manager.new(
      email: "davigeismar+#{subdomain}@yunoo.io",
      password: 'password',
      password_confirmation: 'password',
      account: @account
    )
    m.save(validate: false)
  end

  def create_billing_detail
    FactoryBot.create(
      :billing_detail,
      account: @account,
      send_invoice_after_checkout: true
    )
  end

  def create_faqs
    Mobility.with_locale @account.default_locale do
      FactoryBot.create_list(
        :frequently_asked_question,
        3,
        { account: @account }
      )
    end
  end

  def update_authors
    @account.authors.each do |author|
      Mobility.with_locale @account.default_locale do
        author.update(
          first_name: FFaker::Name.first_name,
          last_name: FFaker::Name.last_name,
          bio: FFaker::Lorem.sentences(1).first,
          headline: FFaker::Lorem.sentences(1).first
        )
      end
    end
  end

  def create_testimonials
    Mobility.with_locale @account.default_locale do
      FactoryBot.create_list(
        :testimonial,
        3,
        { account: @account }
      )
    end
  end

  def create_arguments
    Mobility.with_locale @account.default_locale do
      FactoryBot.create_list(
        :argument,
        3,
        { account: @account }
      )
    end
  end

  def create_published_products
    Mobility.with_locale @account.default_locale do
      FactoryBot.create_list(
        :product,
        3,
        {
          account: @account,
          learning_item: @account.programs.first,
          publication_status: 'published'
        }
      )
    end
  end

  def sync_with_lms
    SyncLmsService.call(@account.id)
  end
end
