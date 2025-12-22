class AccountCreationService < ApplicationService
  include StripeSupport
  include Rails.application.routes.url_helpers
  attr_accessor(
    :self_register,
    :stripe_payment_data,
    :name,
    :subdomain,
    :account_owner_email,
    :account_owner_first_name,
    :account_owner_last_name,
    :managers,
    :default_language_code,
    :lms_type,
    :enterprise_features,
    :default_currency_code,
    :extra_currency_codes,
    :extra_language_codes,
    :payment_processor,
    :with_stripe_account,
    :theme,
    :rise_up_session_mode,
    :invoicing_service,
    :three_sixty_learning_company_id,
    :three_sixty_learning_api_key,
    :three_sixty_learning_sso_secret,
    :moodle_api_key,
    :moodle_lms_base_url,
    :three_sixty_learning_base_url,
    :rise_up_sso_secret,
    :rise_up_base_url,
    :rise_up_private_api_key,
    :rise_up_public_api_key,
    :canvas_api_access_token,
    :canvas_instructure_base_url,
    :default_canvas_instructure_account_id,
    :test_stripe_account_api_key,
    :live_stripe_account_api_key,
    :test_paystack_private_key,
    :test_paystack_public_key,
    :live_paystack_private_key,
    :live_paystack_public_key,
    :google_map_api_key,
    :iban,
    :bic,
    :bank_account_name,
    :riseup_mode,
    :rise_up_company_id,
    :rise_up_hmac_webhook_signature_secret,
    :riseup_cloud
  )

  # should only specify if account has enterprise features or not
  def initialize(
    name: nil,
    subdomain:,
    account_owner_email:,
    default_language_code:, default_currency_code:, lms_type:, enterprise_features:, account_owner_first_name: nil,
    account_owner_last_name: nil,
    managers: [],
    account: nil,
    stripe_payment_data: nil,
    self_register: false,
    extra_language_codes: [],
    extra_currency_codes: [],
    payment_processor: 'stripe',
    invoicing_service: 'stripe',
    with_stripe_account: true,
    theme: nil,
    with_lms_sync: false,
    rise_up_session_mode: 'session_group',
    three_sixty_learning_company_id: nil,
    three_sixty_learning_api_key: nil,
    three_sixty_learning_sso_secret: nil,
    moodle_api_key: nil,
    moodle_lms_base_url: nil,
    three_sixty_learning_base_url: nil,
    rise_up_sso_secret: nil,
    rise_up_base_url: nil,
    rise_up_private_api_key: nil,
    rise_up_public_api_key: nil,
    riseup_mode: 'production',
    riseup_cloud: 'aws',
    canvas_api_access_token: nil,
    canvas_instructure_base_url: nil,
    default_canvas_instructure_account_id: nil,
    test_stripe_account_api_key: nil,
    live_stripe_account_api_key: nil,
    test_paystack_private_key: nil,
    test_paystack_public_key: nil,
    live_paystack_private_key: nil,
    live_paystack_public_key: nil,
    google_map_api_key: nil,
    iban: nil,
    bic: nil,
    bank_account_name: nil,
    rise_up_hmac_webhook_signature_secret: nil,
    rise_up_company_id: nil
  )
    @account = account # Set the provided account
    self.with_stripe_account = with_stripe_account
    self.invoicing_service = invoicing_service
    self.name = name
    self.subdomain = subdomain.parameterize
    self.stripe_payment_data = stripe_payment_data
    self.self_register = self_register
    self.account_owner_email = account_owner_email
    self.account_owner_first_name = account_owner_first_name
    self.account_owner_last_name = account_owner_last_name
    self.managers = managers
    self.default_language_code = default_language_code
    self.extra_language_codes = extra_language_codes
    self.default_currency_code = default_currency_code
    self.extra_currency_codes = extra_currency_codes
    self.lms_type = lms_type
    self.enterprise_features = enterprise_features
    self.three_sixty_learning_company_id = three_sixty_learning_company_id
    self.three_sixty_learning_api_key = three_sixty_learning_api_key
    self.three_sixty_learning_sso_secret = three_sixty_learning_sso_secret
    self.three_sixty_learning_base_url = three_sixty_learning_base_url
    self.moodle_api_key = moodle_api_key
    self.moodle_lms_base_url = moodle_lms_base_url
    self.rise_up_session_mode = rise_up_session_mode
    self.payment_processor = payment_processor
    self.rise_up_sso_secret = rise_up_sso_secret
    self.rise_up_base_url = rise_up_base_url
    self.rise_up_private_api_key = rise_up_private_api_key
    self.rise_up_public_api_key =  rise_up_public_api_key
    self.riseup_mode = riseup_mode
    self.riseup_cloud = riseup_cloud
    self.canvas_api_access_token = canvas_api_access_token
    self.canvas_instructure_base_url = canvas_instructure_base_url
    self.default_canvas_instructure_account_id = default_canvas_instructure_account_id
    self.test_stripe_account_api_key = test_stripe_account_api_key
    self.live_stripe_account_api_key = live_stripe_account_api_key
    self.test_paystack_private_key = test_paystack_private_key
    self.test_paystack_public_key = test_paystack_public_key
    self.live_paystack_private_key = live_paystack_private_key
    self.live_paystack_public_key = live_paystack_public_key
    self.google_map_api_key = google_map_api_key
    self.iban = iban
    self.bic = bic
    self.bank_account_name = bank_account_name
    self.theme = theme
    self.rise_up_hmac_webhook_signature_secret = rise_up_hmac_webhook_signature_secret
    self.rise_up_company_id = rise_up_company_id
  end

  def call
    start_time = Time.now
    I18n.locale = default_language_code
    # ActiveRecord::Base.transaction do
    create_account unless @account.present? # Only create an account if it's not already provided
    create_account_dependencies
    create_maglev_site if theme
    add_enterprise_features if enterprise_features
    # end
    add_tutorial_products
    end_time = Time.now
    Rails.logger.info("Account creation took #{end_time - start_time} seconds")
    @account
  end

  protected

  def create_account
    @account = Account.new(
      self_register:,
      stripe_payment_data:,
      subdomain:,
      payment_processor:,
      invoicing_service:,
      domain: ENV.fetch('APP_DOMAIN', nil),
      email: account_owner_email,
      name: name || subdomain,
      human_name: subdomain,
      lms_type:,
      end_free_trial_date:,
      rise_up_session_mode:,
      rise_up_session_groups_enabled: rise_up_session_mode == 'session_group',
      riseup_mode:,
      riseup_cloud:,
      rise_up_company_id:,
      rise_up_hmac_webhook_signature_secret:,
    )

    @account.save!
  end

  def end_free_trial_date
    return unless self_register

    Time.zone.now + 30.days
  end

  def invoicing_service
    if payment_processor == 'stripe'
      'stripe'
    else
      'yunoo'
    end
  end

  def add_tutorial_products
    # Seed::CreateTutorialProductsService.call(account: a)
    Seed::CreateProductDependenciesService.call(
      account_id: @account.id,
      data_folder: 'tutorial_data',
      language_codes: @account.available_languages_codes
    )
  end

  def create_account_dependencies
    account_owner = AccountOwner.new(
      email: account_owner_email,
      account: @account,
      first_name: account_owner_first_name,
      last_name: account_owner_last_name,
      username: account_owner_email
    )

    Manager.create!(
      email: 'davidgeismar@yunoo.io',
      first_name: 'David',
      last_name: 'Geismar',
      account: @account,
      password: 'password',
      password_confirmation: 'password',
      username: 'davidgeismar'
    )

    if managers.present?
      managers.each do |manager_email|
        man = Manager.new(
          email: manager_email,
          account: @account
        )
        man.invite!
      end
    end

    account_owner.save(validate: false)

    @account.update!(account_owner_id: account_owner.id)
    @account.create_global_config!(
      stripe_account:,
      stripe_account_link: should_create_stripe_account? ? stripe_account_link : nil,
      enable_search: true,
      show_filters_on_homepage: true,
      active_checkout_types_filter: true,
      active_fundings_filter: true,
      active_languages_filter: true,
      active_skills_filter: true,
      email_notifications_activated: true,
      three_sixty_learning_company_id:,
      three_sixty_learning_api_key:,
      three_sixty_learning_sso_secret:,
      moodle_api_key:,
      moodle_lms_base_url:,
      three_sixty_learning_base_url:,
      rise_up_sso_secret:,
      rise_up_base_url:,
      rise_up_private_api_key:,
      rise_up_public_api_key:,
      canvas_api_access_token:,
      canvas_instructure_base_url:,
      default_canvas_instructure_account_id:,
      test_stripe_account_api_key:,
      live_stripe_account_api_key:,
      google_map_api_key:,
      iban:,
      bic:,
      bank_account_name:
    )
    unless @account.self_register
      create_default_language
      create_default_currency
    end
    create_extra_currencies
    create_extra_languages
    Catalog.create!(default_catalog_params)
    create_stripe_billing_portal_configuration if with_stripe_account
    @account.create_app_style!
    @account.create_shop!
    @account.create_pages_and_fields
    @account.account_owner.invite!
    @account.update(status: 'deployed')
    insert_host(subdomain) if Rails.env.development?
  end

  def should_create_stripe_account?
    (with_stripe_account && payment_processor == 'stripe')
  end

  def default_catalog_params
    {
      name: 'default_catalog',
      description: 'The new default catalog',
      account: @account,
      is_default: true
    }.merge!(default_catalog_translatable_params)
  end

  def default_catalog_translatable_params
    translatable_attributes = {}
    @account.available_languages_codes.map do |language_code|
      translatable_attributes["title_#{language_code}"] = I18n.t('demos.catalog.title', locale: language_code) # 'Your brand new catalog is available'
      translatable_attributes["subtitle_#{language_code}"] = I18n.t('demos.catalog.subtitle', locale: language_code) # 'Check out the cards to learn more on how to use it !'
    end
    translatable_attributes
  end

  def create_default_currency
    AccountsCurrency.create(
      currency: Currency.find_by(code: default_currency_code.to_s.upcase),
      default: true,
      account: @account
    )
  end

  def create_default_language
    AccountsLanguage.create(
      language: Language.find_by(code: default_language_code),
      account: @account,
      is_default: true
    )
  end

  def create_extra_languages
    extra_language_codes.each do |language_code|
      AccountsLanguage.create(
        language: Language.find_by(code: language_code),
        account: @account
      )
    end
  end

  def create_extra_currencies
    extra_currency_codes.each do |currency_code|
      AccountsCurrency.create(
        currency: Currency.find_by(code: currency_code),
        account: @account
      )
    end
  end

  def create_stripe_billing_portal_configuration
    individual_customer_portal_config = Stripe::BillingPortal::Configuration.create(
      INDIVIDUAL_STRIPE_CUSTOMER_PORTAL_CONFIGURATION,
      stripe_headers(account: efqm, requested_mode: 'live')
    )
    efqm.update(
      individual_stripe_customer_portal_configuration_id: individual_customer_portal_config.id
    )
  end

  def add_enterprise_features
    enterprise_feature = AppOption.find_by_name('enterprise')
    @account.app_options_subscriptions.create(app_option: enterprise_feature)
  end

  # we automatically create a stripe account for the user
  def stripe_account
    @stripe_account ||= Stripe::Account.create(
      type: 'standard',
      country: 'FR',
      email: @account.email
    )
  end

  # we automatically create a stripe account link for the user linked to that stripe_account
  def stripe_account_link
    @stripe_account_link ||= Stripe::AccountLink.create(
      account: stripe_account.id,
      refresh_url: stripe_account_link_refresh_url,
      return_url: stripe_account_link_return_url,
      type: 'account_onboarding'
    )
  end

  def stripe_account_link_refresh_url
    generate_stripe_account_link_url(
      protocol: 'https',
      stripe_account_id: stripe_account['id'],
      host: ENV.fetch('PLATFORM_ROOT_DOMAIN', nil)
    )
  end

  def stripe_account_link_return_url
    stripe_connected_account_registration_completed_url(
      protocol: 'https',
      host: ENV.fetch('APP_DOMAIN', nil),
      subdomain: 'app',
      stripe_account_id: stripe_account['id'],
      from_redirection: 'stripe'
    )
  end

  def create_maglev_site
    @account.create_maglev_site(theme:)
  end

  def insert_host(subdomain)
    file_path = Rails.root.join('config', 'environments', 'development.rb')
    temp_file_path = Rails.root.join('config', 'environments', 'temp_development.rb')

    File.open(temp_file_path, 'w') do |temp_file|
      File.foreach(file_path) do |line|
        temp_file.puts(line)
        temp_file.puts("  config.hosts << \"#{subdomain}.lvh.me\"") if line.include?('# INSERT_NEW_HOST')
      end
    end

    # Replace the original file with the modified temporary file
    FileUtils.mv(temp_file_path, file_path)
  end
end
