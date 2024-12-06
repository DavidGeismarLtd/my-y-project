# frozen_string_literal: true

namespace :after_production_db_pull do
  desc 'Reset db for development'
  task update_accounts_subdomain: :environment do
    # PLATFORM ACCOUNT FOR THIS CONNECTED ACCOUNT IS YUNOO-STAGING
    # DEMO CL LIVE STAGING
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
    # staging_stripe_account = {
    #   'id' => 'acct_1IsyEcKKjaxwtHS6',
    #   'type' => 'standard',
    #   'email' => 'dageismar+test-stripe-staging-7@gmail.com',
    #   'object' => 'account',
    #   'country' => 'FR',
    #   'created' => 1_621_464_686,
    #   'metadata' => {},
    #   'settings' => {
    #     'payouts' => {
    #       'schedule' => {
    #         'interval' => 'daily', 'delay_days' => 7
    #       }, 'statement_descriptor' => nil, 'debit_negative_balances' => true
    #     }, 'branding' => {
    #       'icon' => nil, 'logo' => nil, 'primary_color' => nil, 'secondary_color' => nil
    #     }, 'payments' => {
    #       'statement_descriptor' => nil, 'statement_descriptor_kana' => nil, 'statement_descriptor_kanji' => nil
    #     }, 'dashboard' => {
    #       'timezone' => 'Etc/UTC', 'display_name' => nil
    #     }, 'card_issuing' => {
    #       'tos_acceptance' => {
    #         'ip' => nil, 'date' => nil
    #       }
    #     }, 'card_payments' => {
    #       'decline_on' => {
    #         'avs_failure' => false, 'cvc_failure' => true
    #       }, 'statement_descriptor_prefix' => nil
    #     }, 'bacs_debit_payments' => {}, 'sepa_debit_payments' => {}
    #   },
    #   'capabilities' => {},
    #   'requirements' => {
    #     'errors' => [], 'past_due' => ['external_account', 'tos_acceptance.date',
    #                                    'tos_acceptance.ip'], 'currently_due' => ['business_profile.product_description', 'business_profile.support_phone', 'business_profile.url', 'email', 'external_account', 'tos_acceptance.date', 'tos_acceptance.ip'], 'eventually_due' => ['business_profile.product_description', 'business_profile.support_phone', 'business_profile.url', 'email', 'external_account', 'tos_acceptance.date', 'tos_acceptance.ip'], 'disabled_reason' => 'requirements.past_due', 'current_deadline' => nil, 'pending_verification' => []
    #   },
    #   'business_type' => nil,
    #   'tos_acceptance' => {
    #     'ip' => nil, 'date' => nil, 'user_agent' => nil
    #   },
    #   'charges_enabled' => false,
    #   'payouts_enabled' => false,
    #   'business_profile' => {
    #     'mcc' => nil, 'url' => nil, 'name' => nil, 'support_url' => nil, 'support_email' => nil, 'support_phone' => nil, 'support_address' => nil, 'product_description' => nil
    #   },
    #   'default_currency' => 'eur',
    #   'details_submitted' => false,
    #   'external_accounts' => {
    #     'url' => '/v1/accounts/acct_1IsyEcKKjaxwtHS6/external_accounts', 'data' => [], 'object' => 'list', 'has_more' => false, 'total_count' => 0
    #   }
    # }
    Account.find_each do |account|
      gc = account.global_config
      puts "no global config for account #{account.id} #{account.name}" unless gc
      next unless gc
      gc.maintenance_mode = false
      gc.stripe_account = dev_livemode_stripe_account
      gc.save!
      account.subdomain = account.name.gsub(' ', '').underscore
      account.payment_mode = 'test'
      account.stripe_account_mode = 'test'
      account.domain = 'lvh.me'
      account.individual_stripe_customer_portal_configuration_id = ENV['DEMO_CL_LIVE_STAGING_INDIVIDUAL_CUSTOMER_PORTAL_CONFIGURATION_ID']
      account.global_config.update(
        live_stripe_account_api_key: nil, # test stripe connected account dont have a live key
        test_stripe_account_api_key: ENV['STRIPE_DEMO_PROD_TEST_CONNECTED_ACCOUNT_TEST_KEY_SECRET_API_KEY']
      )
      unless User.find_by(email: 'davidgeismar@yunoo.io', account_id: account.id)
        manager = Manager.new(
          email: 'davidgeismar@yunoo.io',
          password: 'password',
          password_confirmation: 'password',
          account_id: account.id
        )
        manager.save(validate: false)
      end
      account.subdomain = 'app' if account.name == 'main_app'
      account.save!
    end
  end
  desc 'Reset stripe products for development'
  task update_demo_products: :environment do
    demos = Account.where("lower(subdomain) LIKE ?", "%demo%")
    real_demos = Account.where(demo_status: true)
    all_demos = demos + real_demos
    demos.each do |demo|
      demo.products.each do |product|
        product.stripe_test_product_id = nil
        product.stripe_live_product_id = nil
        product.stripe_live_price_id = nil
        product.stripe_test_price_id = nil
        product.save(validate: false)
      end
    end
  end
end
