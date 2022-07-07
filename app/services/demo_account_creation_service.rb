%w[
  testimonial
  frequently_asked_question
  billing_detail
  product
  argument
].each do |resource|
  require Rails.root.join('spec', 'factories', "#{resource}.rb")
end

class DemoAccountCreationService
  include Rails.application.routes.url_helpers
  def initialize(subdomain, account_owner_email)
    @subdomain = subdomain
    @account_owner_email = account_owner_email
  end

  def perform
    ActiveRecord::Base.transaction do
      @account = Account.new(
        subdomain: @subdomain,
        domain: ENV['APP_DOMAIN'],
        email: @account_owner_email,
        name: @subdomain,
        human_name: @subdomain
      )

      @account.save!
      create_plan_subscription
      create_account_dependencies
      seed_account
    end
  end

  private

  def create_account_dependencies
    account_owner = AccountOwner.new(
      email: @account_owner_email,
      account: @account
    )
    account_owner.skip_confirmation!
    account_owner.save(validate: false)
    @account.update!(account_owner_id: account_owner.id)
    @account.create_global_config!(
      learning_company_id: ENV['DEMO_LEARNING_COMPANY_ID'],
      learning_api_key: ENV['DEMO_LEARNING_API_KEY'],
      learning_sso_secret: ENV['DEMO_LEARNING_SSO_SECRET'],
      lms_base_url: ENV['DEMO_LMS_BASE_URL'],
      stripe_account: stripe_account,
      stripe_account_link: stripe_account_link
    )
    @account.create_app_style!
    @account.create_shop!(
      currency: 'EUR'
    )
    @account.create_page_and_fields
    @account.account_owner.invite!
    @account.update(status: 'deployed')
  end

  def create_plan_subscription
    @account.plans_subscriptions.create(
      plan: Plan.find_by_name('premium')
    )
  end

  def stripe_account
    @stripe_account ||= Stripe::Account.create(
      type: 'standard',
      country: 'FR',
      email: @account.email
    )
  end

  def seed_account
    create_billing_detail
    create_manager
    sync_with_360
    create_testimonials
    create_arguments
    create_faqs
    create_published_products
    update_authors
  end

  def create_manager
    m = Manager.new(
      email: "isabellemeunier+#{@subdomain}@yunoo.io",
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
          first_name: Faker::Name.first_name,
          last_name: Faker::Name.last_name,
          bio: Faker::Lorem.sentences(number: 1),
          headline: Faker::Lorem.sentences(number: 1)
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

  def sync_with_360
    Sync360Service.call(@account.id)
  end

  def stripe_account_link
    @stripe_account_link ||= Stripe::AccountLink.create(
      account: stripe_account.id,
      refresh_url: generate_stripe_account_link_url(
        protocol: 'https',
        stripe_account_id: stripe_account['id'],
        host: ENV['PLATFORM_ROOT_DOMAIN']
      ),
      return_url: new_user_session_url(
        protocol: 'https',
        host: @account.domain,
        subdomain: @account.subdomain,
        from_redirection: 'stripe'
      ),
      type: 'account_onboarding'
    )
  end
end
