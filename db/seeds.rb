# frozen_string_literal: true

unless Rails.env.production?
  ENV['SEEDING'] = 'true'
  include Rails.application.routes.url_helpers
  Rails.cache.clear
  Shop.destroy_all
  GlobalConfig.destroy_all
  BillingDetail.destroy_all
  AppStyle.destroy_all
  Product.destroy_all
  Account.destroy_all
  User.destroy_all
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
      sepa_debit_payments: {}
    },
    type: 'standard'
  }

  # create_languages
  %w[fr en de es it pl].each do |locale|
    Language.create!(
      name: locale,
      code: locale
    )
  end

  # create currencies
  %w[EUR USD GBP ZAR].each do |currency|
    Currency.create!(
      code: currency,
      name: currency,
      country_code: currency
    )
  end

  # create enterprise app_option
  AppOption.create!(
    name: 'enterprise'
  )

  Account.create!(
    subdomain: 'app',
    name: 'main_app',
    human_name: 'main_app',
    lms_type: 'no_lms',
    email: 'davidgeismar@yunoo.io'
  )

  Account.create!(
    name: 'api', 
    subdomain: 'api', 
    domain: ENV.fetch('APP_DOMAIN'), 
    email: "davidgeismar@yunoo.io", 
    lms_type: "rise_up"
  )

  [
    # {
    #   subdomain: '360L-fr-eur-nomaglev-with-stripe-no-enterprise',
    #   name: '360L-fr-eur-nomaglev-with-stripe-no-enterprise',
    #   human_name: '360L-fr-eur-nomaglev-with-stripe-no-enterprise',
    #   account_owner_email: 'davidgeismar@yunoo.io',
    #   default_language_code: 'fr',
    #   extra_language_codes: [],
    #   default_currency_code: 'EUR',
    #   extra_currency_codes: [],
    #   payment_processor: 'stripe',
    #   with_payment_processor_sync: true,
    #   lms_type: 'three_sixty_learning',
    #   with_maglev: false,
    #   enterprise_features: false,
    #   openai: false
    # },
    # {
    #   subdomain: '360L-fr-en-eur-gbp-maglev-with-stripe-enterprise',
    #   name: '360L-fr-en-eur-gbp-maglev-with-stripe-enterprise',
    #   human_name: '360L-fr-en-eur-gbp-maglev-with-stripe-enterprise',
    #   account_owner_email: 'davidgeismar@yunoo.io',
    #   default_language_code: 'fr',
    #   extra_language_codes: ['en'],
    #   default_currency_code: 'EUR',
    #   extra_currency_codes: ['GBP'],
    #   payment_processor: 'stripe',
    #   with_payment_processor_sync: true,
    #   lms_type: 'three_sixty_learning',
    #   with_maglev: false,
    #   enterprise_features: true,
    #   openai: false
    # },
    # {
    #   subdomain: 'riseup-fr-eur-nomaglev-with-stripe-no-enterprise',
    #   name: 'riseup-fr-eur-nomaglev-with-stripe-no-enterprise',
    #   human_name: 'riseup-fr-eur-nomaglev-with-stripe-no-enterprise',
    #   account_owner_email: 'davidgeismar@yunoo.io',
    #   default_language_code: 'fr',
    #   extra_language_codes: [],
    #   default_currency_code: 'EUR',
    #   extra_currency_codes: [],
    #   payment_processor: 'stripe',
    #   rise_up_session_mode: 'session_group',
    #   with_payment_processor_sync: true,
    #   lms_type: 'rise_up',
    #   with_maglev: false,
    #   enterprise_features: false,
    #   openai: false
    # },
    {
      subdomain: 'riseup-fr-en-eur-gbp-with-stripe-enterprise',
      name: 'riseupcontent',
      human_name: 'riseup-fr-en-eur-gbp-with-stripe-enterprise',
      account_owner_email: 'davidgeismar@yunoo.io',
      rise_up_session_mode: 'session_group',
      default_language_code: 'fr',
      extra_language_codes: ['en'],
      default_currency_code: 'EUR',
      extra_currency_codes: ['GBP'],
      lms_type: 'rise_up',
      with_maglev: false,
      payment_processor: 'stripe',
      with_payment_processor_sync: true,
      enterprise_features: true,
      openai: false
    },
    {
      subdomain: 'riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise',
      name: 'riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise',
      human_name: 'riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise',
      account_owner_email: 'davidgeismar@yunoo.io',
      rise_up_session_mode: 'session_group',
      default_language_code: 'fr',
      extra_language_codes: ['en'],
      default_currency_code: 'EUR',
      extra_currency_codes: ['GBP'],
      lms_type: 'rise_up',
      with_maglev: true,
      payment_processor: 'stripe',
      with_payment_processor_sync: true,
      enterprise_features: true,
      openai: false
    }
    # {
    #   subdomain: 'riseup-en-zar-maglev-with-paystack-enterprise',
    #   name: 'riseup-en-zar-maglev-with-paystack-enterprise',
    #   human_name: 'riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise',
    #   account_owner_email: 'davidgeismar@yunoo.io',
    #   default_language_code: 'en',
    #   extra_language_codes: [],
    #   default_currency_code: 'ZAR',
    #   extra_currency_codes: [],
    #   payment_processor: 'paystack',
    #   with_paystack_sync: true,
    #   lms_type: 'rise_up',
    #   with_maglev: true,
    #   enterprise_features: true,
    #   openai: false
    # }
    # {
    #   subdomain: 'canvas-en-zar-maglev-with-paystack-enterprise',
    #   name: 'canvas-en-zar-maglev-with-paystack-enterprise',
    #   human_name: 'riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise',
    #   account_owner_email: 'davidgeismar@yunoo.io',
    #   default_language_code: 'en',
    #   extra_language_codes: [],
    #   default_currency_code: 'ZAR',
    #   extra_currency_codes: [],
    #   with_payment_processor_sync: true,
    #   payment_processor: 'paystack',
    #   lms_type: 'canvas_instructure',
    #   with_maglev: true,
    #   enterprise_features: true,
    #   openai: false
    # }
  ].each do |account_config|
    DemoAccountCreationService.call(
      name: account_config[:name],
      subdomain: account_config[:subdomain],
      account_owner_email: account_config[:account_owner_email] || 'davidgeismar@yunoo.io',
      default_language_code: account_config[:default_language_code] || 'fr',
      extra_language_codes: account_config[:extra_language_codes] || [],
      default_currency_code: account_config[:default_currency_code] || 'eur',
      extra_currency_codes: account_config[:extra_currency_codes] || [],
      rise_up_session_mode: account_config[:rise_up_session_mode] || 'session',
      lms_type: account_config[:lms_type],
      with_maglev: account_config[:with_maglev],
      enterprise_features: account_config[:enterprise_features],
      logo_url: account_config[:logo_url],
      company_domain: account_config[:company_domain],
      payment_processor: account_config[:payment_processor] || 'stripe',
      with_payment_processor_sync: account_config[:with_payment_processor_sync] || true,
      openai: account_config[:openai],
      context: account_config[:context],
      industry: account_config[:industry]
    )
  end
end
