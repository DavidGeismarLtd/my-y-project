require Rails.root.join('lib/maglev_legacy_site_importer').to_s

# bundle exec rake accounts:create_account\["demo-sub","davidgeismar+demo-moodle@yunoo.io","fr","EUR","moodle","true"\]
# bundle exec rake accounts:create_account\["demo-sub","davidgeismar+demo-sub@yunoo.io","fr","EUR","three_sixty_learning","true"\]
# bundle exec rake accounts:create_demo_account\["demo-sub","davidgeismar+demo-sub@yunoo.io","fr","EUR","three_sixty_learning","true"\]
# Don't forget to add config.hosts << "demo-suba.lvh.me" to development.rb
# bundle exec rake accounts:create_demo_account\["demo-moodle","davidgeismar+demo-moodle-2@yunoo.io","fr","EUR","moodle","true"\]
# bundle exec rake accounts:create_demo_account\["dormakaba123","davidgeismar+demo-dormakaba-2@yunoo.io","fr","EUR","rise_up","true","dormakaba.com","true","nil","nil"\]
# rake accounts:create_demo_account\["maikers-instiitute","davidgeismar+maikers@yunoo.io","fr","en","EUR","USD","rise_up","true","true","nil","https://maikersinstitute.com/wp-content/uploads/2023/09/Design-sans-titre-2-e1695256881243-1024x92.png","true","Maikers Institute is a professional training organization specialized in artificial Intelligence. It creates and distributes trainings about ChatGpt LLMs and more generally the transformative power of AI on the workforce and the economy.","Education"\]
class DemoAccountCreationService < AccountCreationService
  attr_accessor :with_lms_sync, :company_domain, :logo_url, :openai, :context, :industry,
                :with_payment_processor_sync, :with_lms_item, :rise_up_session_mode, :riseup_mode, :riseup_cloud

  include Rails.application.routes.url_helpers
  def initialize(
    name: nil,
    subdomain:,
    default_currency_code:, enterprise_features: true, lms_type: 'rise_up', account_owner_email: 'davidgeismar@yunoo.io',
    account_owner_first_name: 'David', account_owner_last_name: 'Geismar', managers: [],
    default_language_code: 'fr', payment_processor: 'stripe', invoicing_service: 'stripe', extra_language_codes: [],
    extra_currency_codes: [],
    logo_url: nil,
    with_stripe_account: true,
    with_payment_processor_sync: true,
    with_lms_sync: true,
    with_lms_item: false,
    company_domain: nil,
    context: nil,
    openai: false,
    industry: nil,
    with_maglev: false,
    rise_up_session_mode: 'session',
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
    canvas_api_access_token: ENV.fetch('DEMO_CANVAS_API_ACCESS_TOKEN', nil),
    canvas_instructure_base_url: ENV.fetch('DEMO_CANVAS_INSTRUCTURE_BASE_URL', nil),
    default_canvas_instructure_account_id: ENV.fetch('DEMO_CANVAS_INSTRUCTURE_ACCOUNT_ID', nil),
    # INSERT_NEW_LMS_CREDENTIALS
    test_stripe_account_api_key: ENV.fetch('STRIPE_DEMO_PROD_TEST_CONNECTED_ACCOUNT_TEST_KEY_SECRET_API_KEY', nil),
    live_stripe_account_api_key: nil, # connected account in test mode dont have live key
    test_paystack_private_key: ENV.fetch('DEMO_TEST_PAYSTACK_PRIVATE_KEY', nil),
    test_paystack_public_key: ENV.fetch('DEMO_TEST_PAYSTACK_PUBLIC_KEY', nil),
    live_paystack_private_key: ENV.fetch('DEMO_TEST_PAYSTACK_PRIVATE_KEY', nil),
    live_paystack_public_key: ENV.fetch('DEMO_TEST_PAYSTACK_PUBLIC_KEY', nil),
    google_map_api_key: ENV.fetch('DEMO_GOOGLE_MAP_API_KEY', nil),
    iban: ENV.fetch('DEMO_IBAN', nil),
    bic: ENV.fetch('DEMO_BIC', nil),
    bank_account_name: ENV.fetch('DEMO_BANK_ACCOUNT_NAME', nil),
    riseup_mode: 'production',
    riseup_cloud: 'aws'
  )
    super(
      name:,
      subdomain:,
      account_owner_email:,
      account_owner_first_name:,
      account_owner_last_name:,
      managers: [],
      default_language_code:,
      extra_language_codes:,
      default_currency_code:,
      extra_currency_codes:,
      lms_type:,
      enterprise_features:,
      with_stripe_account:,
      rise_up_session_mode:,
      payment_processor:,
      invoicing_service:,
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
      test_paystack_private_key:,
      test_paystack_public_key:,
      live_paystack_private_key:,
      live_paystack_public_key:,
      google_map_api_key:,
      iban:,
      bic:,
      bank_account_name:,
      theme: with_maglev ? 'classic' : nil,
      riseup_mode:,
      riseup_cloud:,
    ) # this will pass param1 and param2 to the superclass's initializer
    self.with_lms_sync = with_lms_sync # here we set the extra parameter in the ChildClass
    self.company_domain = company_domain
    self.with_payment_processor_sync = with_payment_processor_sync
    self.logo_url = logo_url
    self.openai = openai
    self.context = context
    self.industry = industry
    self.with_lms_item = with_lms_item
    self.riseup_mode = riseup_mode
    self.riseup_cloud = riseup_cloud
  end

  def all_language_codes
    @all_language_codes ||= [default_language_code, extra_language_codes].flatten.map(&:to_sym)
  end

  def call
    DemoAccountMailer.with(subdomain:).new_demo_account_creation_started.deliver_later
    start_time = Time.now
    ActiveRecord::Base.transaction do
      # HACK: to prevent account creation to fail because of clearbit
      final_context
      # end hack
      create_account
      @account.update(stripe_active: true)
      @account.update(rise_up_session_mode: determine_rise_up_session_mode,
                      rise_up_session_groups_enabled: determine_rise_up_session_groups_enabled)
      create_account_dependencies
      add_enterprise_features if enterprise_features
    end
    ActiveRecord::Base.transaction do
      seed_account
    end
    end_time = Time.now
    Rails.logger.info("Demo Account creation took #{end_time - start_time} seconds")
    @account
  end

  protected

  def determine_rise_up_session_groups_enabled
    if riseup_custom_account_provided?
      false
    else
      true
    end
  end

  def determine_rise_up_session_mode
    if riseup_custom_account_provided?
      'session'
    else
      'session_group'
    end
  end

  def create_account_dependencies
    account_owner = if account_owner_email == 'davidgeismar@yunoo.io'
                      AccountOwner.new(
                        email: account_owner_email,
                        account: @account,
                        password: 'password',
                        password_confirmation: 'password',
                        username: account_owner_email
                      )
                    else
                      AccountOwner.new(
                        email: account_owner_email,
                        account: @account,
                        username: account_owner_email
                      )
                    end
    account_owner.save(validate: false)
    @account.update!(account_owner_id: account_owner.id, demo_status: true, riseup_mode:, riseup_cloud:)
    @account.create_global_config!(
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
      # INSERT_NEW_LMS_CREDENTIALS
      test_stripe_account_api_key:,
      live_stripe_account_api_key:,
      test_paystack_private_key:,
      test_paystack_public_key:,
      live_paystack_private_key:,
      live_paystack_public_key:,
      google_map_api_key:,
      iban:,
      bic:,
      bank_account_name:,
      stripe_account: { id: stripe_account_id },
      show_filters_on_homepage: true,
      activate_authors_module: true,
      active_checkout_types_filter: true,
      active_fundings_filter: true,
      active_languages_filter: true,
      active_skills_filter: true,
      enable_search: true,
      email_notifications_activated: false
    )
    AccountsCurrency.create(
      currency: Currency.find_by(code: default_currency_code),
      account: @account,
      default: true
    )
    AccountsLanguage.create(
      language: Language.find_by(code: default_language_code),
      account: @account,
      is_default: true
    )
    create_extra_currencies
    create_extra_languages
    Catalog.create!(default_catalog_params)
    @account.create_app_style
    customize_styles if company_domain || logo_url
    @account.create_shop!
    @account.update(status: 'deployed', stripe_account_mode: 'test')

    @account.account_owner.invite! if account_owner_email != 'davidgeismar@yunoo.io'
    DemoAccountMailer.with(account: @account).new_demo_account_created.deliver_later
    # insert into_file
    insert_host(subdomain) if Rails.env.development?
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

  def create_pages_and_fields
    Seed::CreatePagesAndFieldsJob.perform_later(
      account_id: @account.id,
      with_open_ai: openai,
      industry: final_industry,
      language_codes: all_language_codes,
      maglev_theme: theme
    )
  end

  def stripe_account_id
    return ENV.fetch('STRIPE_DEMO_PROD_TEST_CONNECTED_ACCOUNT_ID') if Rails.env.production? || Rails.env.development?

    ENV.fetch('DEMO_LIVE_STAGING_CLIENT_STRIPE_ACCOUNT_ID') if Rails.env.staging?
  end

  def seed_account
    create_pages_and_fields
    create_manager
    sync_with_lms if with_lms_sync && @account.has_lms?
    create_published_products if with_lms_sync
  end

  def create_lms_objects
    "Seed::#{lms_type.camelize}::CreateLmsObjectsService".constantize.call(@account)
  end

  def create_manager
    m = Manager.new(
      email: "davidgeismar+#{subdomain}@yunoo.io",
      password: 'password',
      password_confirmation: 'password',
      account: @account,
      username: "davidgeismar+#{subdomain}@yunoo.io"
    )
    m.save(validate: false)
  end

  def customize_styles
    start_time = Time.now
    app_style = @account.app_style
    app_style.update(style_config)
    attach_logos
    end_time = Time.now
    elapsed_time = end_time - start_time

    Rails.logger.info "-----------------------Time taken to customize styles customize styles: #{elapsed_time.round(4)} seconds--------------------------------------------------"
  end

  def style_config
    ::Seed::BrandDesignConfigService.call(
      logo_url: final_logo_url
    )
  end

  def context_from_clearbit
    @clearbit_context ||= clearbit_company_informations['description']
  rescue NoMethodError
    'An educational company providing training and courses'
  end

  def clearbit_company_informations
    Clearbit.key = ENV.fetch('CLEARBIT_KEY')
    @clearbit_company_informations ||= Clearbit::Company.find(domain: company_domain)
  end

  def attach_logos
    start_time = Time.now
    app_style = @account.app_style
    app_style.app_logo.attach(io: URI.open(final_logo_url), filename: 'logo.png')
    app_style.app_logo_footer.attach(io: URI.open(final_logo_url), filename: 'logo_footer.png')
    app_style.app_favicon.attach(io: URI.open(final_logo_url), filename: 'favicon.png')
    end_time = Time.now
    elapsed_time = end_time - start_time
    Rails.logger.info "-----------------------Time taken to attach logos : #{elapsed_time.round(4)} seconds--------------------------------------------------"
  end

  def final_context
    @final_context ||= if context
                         context
                       elsif company_domain
                         context_from_clearbit
                       end
  end

  def final_industry
    @final_industry ||= if industry
                          industry
                        elsif company_domain
                          industry_from_clearbit
                        end
  end

  def industry_from_clearbit
    @industry_from_clearbit ||= if clearbit_company_informations['category']['subIndustry']
                                  clearbit_company_informations['category']['subIndustry']
                                elsif clearbit_company_informations['category']['industry']
                                  clearbit_company_informations['category']['industry']
                                elsif clearbit_company_informations['category']['industryGroup']
                                  clearbit_company_informations['category']['industryGroup']
                                elsif clearbit_company_informations['category']['sector']
                                  clearbit_company_informations['category']['sector']
                                end
  end

  def final_logo_url
    @final_logo_url ||= company_domain ? clearbit_company_informations['logo'] : logo_url
  end

  def create_published_products
    if riseup_custom_account_provided?
      add_tutorial_products
    elsif openai
      create_demo_products_with_openai
    else
      create_products_with_seed
    end
  end

  def riseup_custom_account_provided?
    rise_up_base_url != ENV.fetch('DEMO_RISE_UP_LMS_BASE_URL')
  end

  def create_demo_products_with_openai
    Seed::OpenAi::CreateProductDependenciesService.call(
      account: @account,
      industry: final_industry,
      context: final_context,
      sync_payment_processor: with_payment_processor_sync,
      language_codes: all_language_codes,
      with_lms_item:
    )
  end

  def create_products_with_seed
    Seed::CreateProductDependenciesService.call(
      account_id: @account.id,
      openai:,
      context: final_context,
      industry: final_industry,
      sync_payment_processor: with_payment_processor_sync,
      language_codes: all_language_codes
    )
  end

  def sync_with_lms
    SyncLmsService.call(@account.id)
  end

  def create_maglev_site; end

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
