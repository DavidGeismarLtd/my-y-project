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
# bundle exec rake accounts:create_account\["demo-sub","davidgeismar+demo-moodle@yunoo.io","fr","EUR","moodle","true"\]
# bundle exec rake accounts:create_account\["demo-sub","davidgeismar+demo-sub@yunoo.io","fr","EUR","three_sixty_learning","true"\]
# Don't forget to add   config.hosts << "demo-suba.lvh.me" to development.rb
# bundle exec rake accounts:create_demo_account\["demo-moodle","davidgeismar+demo-moodle-2@yunoo.io","fr","EUR","moodle","true"\]
class DemoAccountCreationService < AccountCreationService
  attr_accessor :with_lms_sync, :with_clearbit_company_domain

  include Rails.application.routes.url_helpers
  def initialize(
    subdomain:,
    account_owner_email:,
    default_language_code:,
    default_currency_code:,
    lms_type:,
    enterprise_features:,
    with_stripe_account: true,
    with_lms_sync: true,
    with_clearbit_company_domain: nil
  )
    super(
      subdomain:,
      account_owner_email:,
      default_language_code:,
      default_currency_code:,
      lms_type:,
      enterprise_features:,
      with_stripe_account: true,
    ) # this will pass param1 and param2 to the superclass's initializer
    self.with_lms_sync = with_lms_sync # here we set the extra parameter in the ChildClass
    self.with_clearbit_company_domain = with_clearbit_company_domain
  end

  def call
    start_time = Time.now
    ActiveRecord::Base.transaction do
      super
      seed_account
    end
    end_time = Time.now
    Rails.logger.info("Demo Account creation took #{end_time - start_time} seconds")
  end

  protected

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
      show_filters_on_homepage: true,
      activate_authors_module: true,
      active_checkout_types_filter: true,
      active_fundings_filter: true,
      active_languages_filter: true,
      active_skills_filter: true,
      enable_search: true
    )
    AccountsCurrency.create(
      currency: Currency.find_by(code: 'EUR'),
      account: @account,
      default: true
    )
    AccountsLanguage.create(
      language: Language.find_by(code: default_language_code),
      account: @account,
      is_default: true
    )
    @account.create_app_style
    customize_styles if with_clearbit_company_domain
    @account.create_shop!
    @account.create_page_and_fields
    @account.update(status: 'deployed')
    # insert into_file
    insert_host(subdomain) if Rails.env.development?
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

  def customize_styles
    start_time = Time.now
    app_style = @account.app_style
    app_style.update(
      ::Seed::BrandDesignConfigService.call(with_clearbit_company_domain)
    )
    attach_logos
    end_time = Time.now
    elapsed_time = end_time - start_time

    Rails.logger.info "-----------------------Time taken to customize styles customize styles: #{elapsed_time.round(4)} seconds--------------------------------------------------"
  end

  def attach_logos
    start_time = Time.now
    app_style = @account.app_style
    logo_url = Clearbit::Company.find(domain: with_clearbit_company_domain)['logo']
    app_style.app_logo.attach(io: URI.open(logo_url), filename: 'logo.png')
    app_style.app_logo_footer.attach(io: URI.open(logo_url), filename: 'logo_footer.png')
    app_style.app_favicon.attach(io: URI.open(logo_url), filename: 'favicon.png')
    end_time = Time.now
    elapsed_time = end_time - start_time
    Rails.logger.info "-----------------------Time taken to attach logos : #{elapsed_time.round(4)} seconds--------------------------------------------------"
  end

  def create_billing_detail
    FactoryBot.create(
      :billing_detail,
      account: @account,
      send_invoice_after_checkout: true
    )
  end

  def create_faqs
    Mobility.with_locale @account.default_language_code do
      FactoryBot.create_list(
        :frequently_asked_question,
        3,
        { account: @account }
      )
    end
  end

  def update_authors
    @account.authors.each do |author|
      Mobility.with_locale @account.default_language_code do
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
    Mobility.with_locale @account.default_language_code do
      FactoryBot.create_list(
        :testimonial,
        3,
        { account: @account }
      )
    end
  end

  def create_arguments
    Mobility.with_locale @account.default_language_code do
      FactoryBot.create_list(
        :argument,
        3,
        { account: @account }
      )
    end
  end

  def create_published_products
    Seed::CreateProductsService.call(account: @account)
  end

  def sync_with_lms
    SyncLmsService.call(@account.id)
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
