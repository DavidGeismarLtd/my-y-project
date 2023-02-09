# frozen_string_literal: true

# Load all factories from the factories directory
Dir[Rails.root.join("spec/factories/**/*.rb")].each do |f|
  require f
end

unless Rails.env.production?
  include Rails.application.routes.url_helpers
  Rails.cache.clear
  GlobalConfig.destroy_all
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
  Seed::CreateLanguagesService.call

  price = 100
  accounts =  %w[demo]
  # create class_method for fr and en
  fr_language = Language.find_by_code('fr')

  en_language = Language.find_by_code('en')
  accounts.each do |account_name|
    plan = Plan.create!(
      price: price,
      name: account_name
    )

    price += 100

    domain = Rails.env.preview? ? 'herokuapp.com' : 'lvh.me'
    subdomain = Rails.env.preview? ? ENV['HEROKU_APP_NAME'] : "#{account_name}"

    account = Account.create!(
      name: "#{account_name}",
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
    ActsAsTenant.current_tenant = account
    gc = GlobalConfig.new(
      stripe_account: dev_livemode_stripe_account,
      # stripe_account_link: account_link,
      account_id: account.id,
      learning_company_id: ENV['LEARNING_COMPANY_ID'],
      learning_api_key: ENV['LEARNING_API_KEY'],
      learning_sso_secret: ENV['SSO_SECRET'],
      lms_base_url: ENV['LMS_BASE_URL'],
      backoffice_language: 'en',
      default_locale: 'en'
    )
    gc.save!
    gc.global_configs_languages.create!(
      language_id: fr_language.id
    )
    gc.global_configs_languages.create!(
      language_id: en_language.id
    )
    AppStyle.create!(
      account_id: account.id
    )
    account.create_page_and_fields

    Shop.create(
      account_id: account.id,
      currency: 'EUR',
    )
    PlansSubscription.create!(
      account_id: account.id,
      plan_id: plan.id
    )

    FactoryBot.create(
      :billing_detail,
      account:
    )
    Sync360Service.call(account.id)
    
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
        learning_item: session
      )
    end
  end


  3.times do
    Argument.create(
      description: FFaker::Company.bs,
      icon: %w[clock chat check bookmark].sample
    )
  end

  # TODO create a selectable with no product
  Account.find_each do |account|
    ActsAsTenant.current_tenant = account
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
  end

  main_account = Account.create!(
     subdomain: "app",
     domain: "lvh.me",
     email: "davidgeismar@yunoo.io",
     name: 'main_app'
  )

  main_account.create_global_config(
    stripe_account: {
      "id": ENV['STRIPE_STAGING_CONNECTED_ACCOUNT_ID']
    },
    # stripe_account_link: account_link,
    account_id: main_account.id,
    learning_company_id: ENV['LEARNING_COMPANY_ID'],
    learning_api_key: ENV['LEARNING_API_KEY'],
    learning_sso_secret: ENV['SSO_SECRET'],
    lms_base_url: ENV['LMS_BASE_URL']
  )

  main_account.global_config.global_configs_languages.create!(
    language_id: fr_language.id
  )
  main_account.global_config.global_configs_languages.create!(
    language_id: en_language.id
  )
  ActsAsTenant.current_tenant = main_account

  super_admin = AccountOwner.new(
    email: 'davidgeismar@yunoo.io',
    password: 'password',
    password_confirmation: 'password',
    account_id: main_account.id,
  )

  AppStyle.create!(
    account_id: main_account.id
  )

  Shop.create!(
    account_id: main_account.id,
    currency: 'EUR',
  )

  super_admin.save!

  main_account.account_owner = super_admin

  main_account.save!

  main_account.create_page_and_fields
end
