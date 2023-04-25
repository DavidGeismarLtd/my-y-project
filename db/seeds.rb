# frozen_string_literal: true

# Load all factories from the factories directory
Dir[Rails.root.join("spec/factories/**/*.rb")].each do |f|
  require f
end

unless Rails.env.production?
  include Rails.application.routes.url_helpers
  Rails.cache.clear
  Shop.destroy_all
  GlobalConfig.destroy_all
  BillingDetail.destroy_all
  AppStyle.destroy_all
  Account.destroy_all
  User.destroy_all
  Plan.destroy_all
  AppOption.destroy_all
  Language.destroy_all

  dev_livemode_stripe_account = {
    id: 'acct_1Lc8s1AR2BXLFdw0',
    object: 'account',
    capabilities: {
      afterpay_clearpay_payments: 'active',
      bacs_debit_payments: 'active',
      bancontact_payments: 'active',
      card_payments: 'active',
      cartes_bancaires_payments: 'pending',
      eps_payments: 'active',
      giropay_payments: 'active',
      ideal_payments: 'active',
      link_payments: 'active',
      p24_payments: 'active',
      sepa_debit_payments: 'active',
      sofort_payments: 'active',
      transfers: 'active'
    },
    charges_enabled: true,
    country: 'GB',
    default_currency: 'gbp',
    details_submitted: true,
    future_requirements: {
      alternatives: [],
      current_deadline: nil,
      currently_due: [],
      disabled_reason: nil,
      errors: [],
      eventually_due: [],
      past_due: [],
      pending_verification: []
    },
    payouts_enabled: true,
    requirements: {
      alternatives: [],
      current_deadline: nil,
      currently_due: [],
      disabled_reason: nil,
      errors: [],
      eventually_due: [],
      past_due: [],
      pending_verification: []
    },
    settings: {
      bacs_debit_payments: {
        display_name: 'Stripe'
      },
      branding: {
        icon: nil,
        logo: nil,
        primary_color: nil,
        secondary_color: nil
      },
      card_issuing: {
        tos_acceptance: {
          date: nil,
          ip: nil
        }
      },
      card_payments: {
        statement_descriptor_prefix: 'YUNOOLIVED',
        statement_descriptor_prefix_kana: nil,
        statement_descriptor_prefix_kanji: nil
      },
      dashboard: {
        display_name: 'yunoo.io',
        timezone: 'Etc/UTC'
      },
      payments: {
        statement_descriptor: 'YUNOO LIVEMODE DEV',
        statement_descriptor_kana: nil,
        statement_descriptor_kanji: nil
      },
      sepa_debit_payments: {

      }
    },
    type: 'standard'
  }

  # create_languages
  %w[fr en de es it pl].each do |locale|
    Language.create(
      name: locale,
      code: locale,
    )
  end
  # Seed::CreateLanguagesService.call
  domain = Rails.env.preview? ? 'herokuapp.com' : 'lvh.me'

  account_configs = %w[ demo ]

  account_configs.each do |account_name|
    subdomain = Rails.env.preview? ? ENV['HEROKU_APP_NAME'] : "#{account_name}"

    account = FactoryBot.create(
      :account,
      :with_shop,
      :with_organizations,
      :with_billing_detail,
      :with_app_style,
      :with_page_and_fields,
      name: account_name,
      human_name: account_name,
      email: "davidgeismar@yunoo.io",
      domain: domain,
      subdomain: subdomain,
      stripe_account_mode: "test",
    )

    ActsAsTenant.current_tenant = account
    account_owner = AccountOwner.new(
      email: account.email,
      account_id: account.id,
      password: 'password',
      password_confirmation: 'password'
    )
    account_owner.save(validate: false)
    account.account_owner = account_owner
    account.save
    FactoryBot.create(
      :global_config,
      :with_search,
      :multilingual,
      :with_filters_on_homepage,
      account_id: account.id,
      three_sixty_learning_company_id: ENV['LEARNING_COMPANY_ID'],
      three_sixty_learning_api_key: ENV['LEARNING_API_KEY'],
      three_sixty_learning_sso_secret: ENV['SSO_SECRET'],
      three_sixty_learning_base_url: ENV['THREE_SIXTY_LEARNING_LMS_BASE_URL'],
      moodle_lms_base_url: ENV['MOODLE_LMS_BASE_URL'],
      backoffice_language: 'en',
      default_locale: 'en'
    )

    SyncLmsService.call(account.id)

    account.programs.first(5).each do |program|
      product = FactoryBot.create(
        :product,
        account: account,
        stripe_live_product_id: nil,
        stripe_test_product_id: nil,
        stripe_test_price_id: nil,
        stripe_live_price_id: nil,
        learning_item: program
      )
     FactoryBot.create(:ticket, account: account, product: product)
    end

    FactoryBot.create(
      :user,
      :manager,
      email: "davidgeismar+manager@yunoo.io",
      account: account,
      password: 'password',
      password_confirmation: 'password',
    )
    FactoryBot.create(
      :user,
      :customer,
      email: "davidgeismar+customer@yunoo.io",
      account: account,
      password: 'password',
      password_confirmation: 'password',
    )

    account.sessions.each do |session|
      Registration.create(
        user_id: Customer.first.id,
        learning_item: session,
        account: account
      )
    end
  end


  3.times do
    Argument.create(
      description: FFaker::Company.bs,
      icon: %w[clock chat check bookmark].sample
    )
  end


  FactoryBot.create(
    :account,
    :with_page_and_fields,
    subdomain: 'app',
    name: 'main_app',
    human_name: 'main_app'
  )
end
