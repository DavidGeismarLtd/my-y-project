%w[
  author
  testimonial
  three_sixty_learning/program
  account
  frequently_asked_question
  billing_detail
  product
  argument
].each do |resource|
  require Rails.root.join('spec', 'factories', "#{resource}.rb")
end

class DemoAccountCreationService < ApplicationService
  attr_accessor :subdomain, :account_owner_email, :default_locale, :lms_type, :enterprise_features, :with_lms_sync

  include Rails.application.routes.url_helpers
  def initialize(subdomain:, account_owner_email:, default_locale:, lms_type:, enterprise_features:,
                 with_lms_sync: true)
    self.subdomain = subdomain
    self.account_owner_email = account_owner_email
    self.default_locale = default_locale
    self.lms_type = lms_type
    self.enterprise_features = enterprise_features
    self.with_lms_sync = with_lms_sync
  end

  def call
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
    enterprise_feature = AppOption.find_or_create_by(name: 'enterprise')

    @account.app_options_subscriptions.create(app_option: enterprise_feature)
  end

  def create_account_dependencies
    account_owner = AccountOwner.new(
      email: account_owner_email,
      account: @account,
      password: 'password',
      password_confirmation: 'password'
    )
    account_owner.save(validate: false)
    @account.update!(account_owner_id: account_owner.id)
    @account.create_global_config!(
      three_sixty_learning_company_id: ENV.fetch('DEMO_LEARNING_COMPANY_ID', nil),
      three_sixty_learning_api_key: ENV.fetch('DEMO_LEARNING_API_KEY', nil),
      three_sixty_learning_sso_secret: ENV.fetch('DEMO_LEARNING_SSO_SECRET', nil),
      moodle_api_key: ENV.fetch('DEMO_MOODLE_API_KEY', nil),
      moodle_lms_base_url: ENV.fetch('DEMO_MOODLE_LMS_BASE_URL', nil),
      three_sixty_learning_base_url: ENV.fetch('DEMO_LMS_BASE_URL', nil),
      rise_up_sso_secret: ENV.fetch('DEMO_RISE_UP_SSO_SECRET', nil),
      rise_up_base_url: ENV.fetch('DEMO_RISE_UP_LMS_BASE_URL', nil),
      rise_up_private_api_key: ENV.fetch('DEMO_RISE_UP_PRIVATE_API_KEY', nil),
      rise_up_public_api_key: ENV.fetch('DEMO_RISE_UP_PUBLIC_API_KEY', nil),
      stripe_account: { id: stripe_account_id },
      default_locale:
    )
    GlobalConfigsLanguage.create(
      language: Language.find_by(code: default_locale),
      global_config: @account.global_config
    )
    @account.create_app_style
    @account.create_shop!(
      currency: 'EUR'
    )
    @account.create_page_and_fields
    @account.update(status: 'deployed')
  end

  def stripe_account_id
    return ENV.fetch('DEMO_LIVE_PROD_CLIENT_STRIPE_ACCOUNT_ID') if Rails.env.production?

    ENV.fetch('DEMO_LIVE_STAGING_CLIENT_STRIPE_ACCOUNT_ID')
  end

  # def non_prod_env?
  #   Rails.env.development? || Rails.env.staging? || Rails.env.preview?
  # end

  def seed_account
    create_billing_detail
    create_manager
    sync_with_lms if with_lms_sync
    create_testimonials
    create_arguments
    create_faqs
    create_published_products if with_lms_sync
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
          learning_item: get_learning_item,
          publication_status: 'published',
          stripe_live_product_id: nil,
          stripe_test_product_id: nil,
          stripe_test_price_id: nil,
          stripe_live_price_id: nil
        }
      )
    end
  end

  def get_learning_item
    case lms_type
    when 'moodle'
      @account.moodle_courses.first
    when 'three_sixty_learning'
      @account.three_sixty_learning_programs.first
    when 'rise_up'
      @account.rise_up_trainings.first
    end
  end

  def sync_with_lms
    SyncLmsService.call(@account.id)
  end
end
