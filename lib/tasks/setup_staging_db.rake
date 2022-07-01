namespace :staging_server do
  desc 'Reset staging db'

  task setup_accounts: :environment do
    staging_stripe_account = {
      'id' => 'acct_1IsyEcKKjaxwtHS6',
      'type' => 'standard',
      'email' => 'dageismar+test-stripe-staging-7@gmail.com',
      'object' => 'account',
      'country' => 'FR',
      'created' => 1_621_464_686,
      'metadata' => {},
      'settings' => {
        'payouts' => {
          'schedule' => {
            'interval' => 'daily', 'delay_days' => 7
          }, 'statement_descriptor' => nil, 'debit_negative_balances' => true
        }, 'branding' => {
          'icon' => nil, 'logo' => nil, 'primary_color' => nil, 'secondary_color' => nil
        }, 'payments' => {
          'statement_descriptor' => nil, 'statement_descriptor_kana' => nil, 'statement_descriptor_kanji' => nil
        }, 'dashboard' => {
          'timezone' => 'Etc/UTC', 'display_name' => nil
        }, 'card_issuing' => {
          'tos_acceptance' => {
            'ip' => nil, 'date' => nil
          }
        }, 'card_payments' => {
          'decline_on' => {
            'avs_failure' => false, 'cvc_failure' => true
          }, 'statement_descriptor_prefix' => nil
        }, 'bacs_debit_payments' => {}, 'sepa_debit_payments' => {}
      },
      'capabilities' => {},
      'requirements' => {
        'errors' => [], 'past_due' => ['external_account', 'tos_acceptance.date', 'tos_acceptance.ip'], 'currently_due' => ['business_profile.product_description', 'business_profile.support_phone', 'business_profile.url', 'email', 'external_account', 'tos_acceptance.date', 'tos_acceptance.ip'], 'eventually_due' => ['business_profile.product_description', 'business_profile.support_phone', 'business_profile.url', 'email', 'external_account', 'tos_acceptance.date', 'tos_acceptance.ip'], 'disabled_reason' => 'requirements.past_due', 'current_deadline' => nil, 'pending_verification' => []
      },
      'business_type' => nil,
      'tos_acceptance' => {
        'ip' => nil, 'date' => nil, 'user_agent' => nil
      },
      'charges_enabled' => false,
      'payouts_enabled' => false,
      'business_profile' => {
        'mcc' => nil, 'url' => nil, 'name' => nil, 'support_url' => nil, 'support_email' => nil, 'support_phone' => nil, 'support_address' => nil, 'product_description' => nil
      },
      'default_currency' => 'eur',
      'details_submitted' => false,
      'external_accounts' => {
        'url' => '/v1/accounts/acct_1IsyEcKKjaxwtHS6/external_accounts', 'data' => [], 'object' => 'list', 'has_more' => false, 'total_count' => 0
      }
    }

    Account.find_each do |account|
      gc = account.global_config
      gc.maintenance_mode = false
      gc.stripe_account = staging_stripe_account
      gc.save!

      account.subdomain = account.name.gsub(' ', '').underscore
      account.domain = 'yunoo-staging.com'
      account.stripe_payment_mode = 'test'
      account.stripe_account_mode = 'test'
      account.save!
      unless User.find_by(email: 'davidgeismar@yunoo.io', account_id: account.id)
        manager = Manager.new(
          email: 'davidgeismar@yunoo.io',
          password: 'password',
          password_confirmation: 'password',
          account_id: account.id
        )
        manager.skip_confirmation!
        manager.save(validate: false)
      end
    end
  end
  task :associate_stripe_staging_account, %i[account_name] => [:environment] do |_task, args|
    staging_stripe_account = {
      'id' => 'acct_1IsyEcKKjaxwtHS6',
      'type' => 'standard',
      'email' => 'dageismar+test-stripe-staging-7@gmail.com',
      'object' => 'account',
      'country' => 'FR',
      'created' => 1_621_464_686,
      'metadata' => {},
      'settings' => {
        'payouts' => {
          'schedule' => {
            'interval' => 'daily', 'delay_days' => 7
          }, 'statement_descriptor' => nil, 'debit_negative_balances' => true
        }, 'branding' => {
          'icon' => nil, 'logo' => nil, 'primary_color' => nil, 'secondary_color' => nil
        }, 'payments' => {
          'statement_descriptor' => nil, 'statement_descriptor_kana' => nil, 'statement_descriptor_kanji' => nil
        }, 'dashboard' => {
          'timezone' => 'Etc/UTC', 'display_name' => nil
        }, 'card_issuing' => {
          'tos_acceptance' => {
            'ip' => nil, 'date' => nil
          }
        }, 'card_payments' => {
          'decline_on' => {
            'avs_failure' => false, 'cvc_failure' => true
          }, 'statement_descriptor_prefix' => nil
        }, 'bacs_debit_payments' => {}, 'sepa_debit_payments' => {}
      },
      'capabilities' => {},
      'requirements' => {
        'errors' => [], 'past_due' => ['external_account', 'tos_acceptance.date', 'tos_acceptance.ip'], 'currently_due' => ['business_profile.product_description', 'business_profile.support_phone', 'business_profile.url', 'email', 'external_account', 'tos_acceptance.date', 'tos_acceptance.ip'], 'eventually_due' => ['business_profile.product_description', 'business_profile.support_phone', 'business_profile.url', 'email', 'external_account', 'tos_acceptance.date', 'tos_acceptance.ip'], 'disabled_reason' => 'requirements.past_due', 'current_deadline' => nil, 'pending_verification' => []
      },
      'business_type' => nil,
      'tos_acceptance' => {
        'ip' => nil, 'date' => nil, 'user_agent' => nil
      },
      'charges_enabled' => false,
      'payouts_enabled' => false,
      'business_profile' => {
        'mcc' => nil, 'url' => nil, 'name' => nil, 'support_url' => nil, 'support_email' => nil, 'support_phone' => nil, 'support_address' => nil, 'product_description' => nil
      },
      'default_currency' => 'eur',
      'details_submitted' => false,
      'external_accounts' => {
        'url' => '/v1/accounts/acct_1IsyEcKKjaxwtHS6/external_accounts', 'data' => [], 'object' => 'list', 'has_more' => false, 'total_count' => 0
      }
    }
    account = Account.find_by_name(args[:account_name])
    gc = account.global_config
    gc.maintenance_mode = false
    gc.stripe_account = staging_stripe_account
    gc.save!
    account.stripe_payment_mode = 'test'
    account.stripe_account_mode = 'live'
    account.save!
  end
end
