class AccountCreationService < ApplicationService
  include Rails.application.routes.url_helpers
  attr_accessor(
    :subdomain,
    :account_owner_email,
    :default_language,
    :lms_type,
    :enterprise_features,
    :default_currency,
    :with_stripe_account
  )

  # should only specify if account has enterprise features or not
  def initialize(
    subdomain:,
    account_owner_email:,
    default_language:,
    default_currency:,
    lms_type:,
    enterprise_features:,
    with_stripe_account: true
  )
    self.with_stripe_account = with_stripe_account
    self.subdomain = subdomain
    self.account_owner_email = account_owner_email
    self.default_language = default_language
    self.default_currency = default_currency
    self.lms_type = lms_type
    self.enterprise_features = enterprise_features
  end

  def call
    I18n.locale = default_language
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
    end
  end

  private

  def create_account_dependencies
    account_owner = AccountOwner.new(
      email: account_owner_email,
      account: @account
    )
    account_owner.save(validate: false)
    @account.update!(account_owner_id: account_owner.id)
    @account.create_global_config!(
      default_locale: default_language,
      stripe_account:,
      stripe_account_link: with_stripe_account ? stripe_account_link : nil
    )
    AccountsCurrency.create(
      currency: Currency.find_by(code: default_currency),
      default: true,
      account: @account
    )
    GlobalConfigsLanguage.create(
      language: Language.find_by(code: default_language),
      global_config: @account.global_config,
      account: @account
    )
    @account.create_app_style!
    @account.create_billing_detail!
    @account.create_shop!
    @account.create_page_and_fields
    @account.account_owner.invite!
    @account.update(status: 'deployed')
  end

  def add_enterprise_features
    enterprise_feature = AppOption.find_by_name('enterprise')
    @account.app_options_subscriptions.create(app_option: enterprise_feature)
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
