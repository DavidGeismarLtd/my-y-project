class AccountCreationService
  include Rails.application.routes.url_helpers
  def initialize(
    subdomain:,
    account_owner_email:,
    default_language:,
    account_currency:,
    lms_type:
  )
    @subdomain = subdomain
    @account_owner_email = account_owner_email
    @default_language = default_language
    @account_currency = account_currency
    @lms_type = lms_type
  end

  def perform
    I18n.locale = @default_language
    ActiveRecord::Base.transaction do
      @account = Account.new(
        subdomain: @subdomain,
        domain: ENV.fetch('APP_DOMAIN', nil),
        email: @account_owner_email,
        name: @subdomain,
        human_name: @subdomain,
        lms_type: @lms_type
      )

      @account.save!
      create_plan_subscription
      create_account_dependencies
    end
  end

  private

  def create_account_dependencies
    account_owner = AccountOwner.new(
      email: @account_owner_email,
      account: @account
    )
    account_owner.save(validate: false)
    @account.update!(account_owner_id: account_owner.id)
    @account.create_global_config!(
      default_locale: @default_language,
      stripe_account:,
      stripe_account_link:
    )
    GlobalConfigsLanguage.create(
      language: Language.find_by(code: @default_language),
      global_config: @account.global_config
    )
    @account.create_app_style!
    @account.create_billing_detail!
    @account.create_shop!(
      currency: @account_currency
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

  def stripe_account_link
    @stripe_account_link ||= Stripe::AccountLink.create(
      account: stripe_account.id,
      refresh_url: generate_stripe_account_link_url(
        protocol: 'https',
        stripe_account_id: stripe_account['id'],
        host: ENV.fetch('PLATFORM_ROOT_DOMAIN', nil)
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
