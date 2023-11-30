class SelfRegisterAccountCreationService < ApplicationService
  attr_accessor(
    :subdomain,
    :account_owner_email,
    :default_language_code,
    :lms_type,
    :enterprise_features,
    :default_currency_code,
    :extra_currency_codes,
    :extra_language_codes
  )

  # should only specify if account has enterprise features or not
  def initialize(
    subdomain:,
    account_owner_email:,
    default_language_code:,
    default_currency_code:,
    lms_type:,
    enterprise_features:,
    extra_language_codes: [],
    extra_currency_codes: []
  )
    self.subdomain = subdomain
    self.account_owner_email = account_owner_email
    self.default_language_code = default_language_code
    self.extra_language_codes = extra_language_codes
    self.default_currency_code = default_currency_code
    self.extra_currency_codes = extra_currency_codes
    self.lms_type = lms_type
    self.enterprise_features = enterprise_features
  end

  def call
    ActiveRecord::Base.transaction do
      create_account
      add_enterprise_features if enterprise_features
    end
    @account
  end

  def create_account
    @account = Account.new(
      subdomain:,
      domain: ENV.fetch('APP_DOMAIN', nil),
      email: account_owner_email,
      name: subdomain,
      human_name: subdomain,
      lms_type:,
      status: 'pending'
    )

    @account.save!

    AccountsCurrency.create(
      currency: Currency.find_by(code: default_currency_code),
      default: true,
      account: @account
    )
    AccountsLanguage.create(
      language: Language.find_by(code: default_language_code),
      account: @account,
      is_default: true
    )

    create_extra_currencies
    create_extra_languages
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

  def add_enterprise_features
    enterprise_feature = AppOption.find_by_name('enterprise')
    @account.app_options_subscriptions.create(app_option: enterprise_feature)
  end
end
