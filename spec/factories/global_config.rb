FactoryBot.define do
  factory :global_config do
    association :account
    three_sixty_learning_company_id { 'company_id' }
    email_recipient { FFaker::Internet.email }
    three_sixty_learning_base_url { 'https://ecommerce-premium.360learning.com/' }
    moodle_lms_base_url { 'https://yunoo.moodle.com/' }
    rise_up_base_url { 'https://yunoo.riseup.ai/' }
    send_customer_confirmation_email { false }
    rise_up_access_token_details { nil }

    stripe_account do
      {
        'id' => 'acct_1Lc8s1AR2BXLFdw0',
        'type' => 'standard',
        'email' => 'nisofiv877@irahada.com',
        'object' => 'account',
        'country' => 'FR',
        'created' => 1_617_021_153,
        'metadata' => {},
        'settings' => {
          'payouts' => {
            'schedule' => {
              'interval' => 'daily',
              'delay_days' => 7
            },
            'statement_descriptor' => nil,
            'debit_negative_balances' => true
          },
          'branding' => {
            'icon' => nil,
            'logo' => nil,
            'primary_color' => nil,
            'secondary_color' => nil
          },
          'payments' => {
            'statement_descriptor' => nil,
            'statement_descriptor_kana' => nil,
            'statement_descriptor_kanji' => nil
          },
          'dashboard' => {
            'timezone' => 'Etc/UTC',
            'display_name' => 'DAVID GEISMAR LTD'
          },
          'card_issuing' => {
            'tos_acceptance' => {
              'ip' => nil,
              'date' => nil
            }
          },
          'card_payments' => {
            'decline_on' => {
              'avs_failure' => false,
              'cvc_failure' => true
            },
            'statement_descriptor_prefix' => nil
          },
          'bacs_debit_payments' => {},
          'sepa_debit_payments' => {}
        },
        'capabilities' => {},
        'requirements' => {
          'errors' => [],
          'past_due' => [
            'external_account',
            'tos_acceptance.date',
            'tos_acceptance.ip'
          ],
          'currently_due' => [
            'business_profile.product_description',
            'business_profile.support_phone',
            'business_profile.url',
            'email',
            'external_account',
            'tos_acceptance.date',
            'tos_acceptance.ip'
          ],
          'eventually_due' => [
            'business_profile.product_description',
            'business_profile.support_phone',
            'business_profile.url',
            'email',
            'external_account',
            'tos_acceptance.date',
            'tos_acceptance.ip'
          ],
          'disabled_reason' => 'requirements.past_due',
          'current_deadline' => nil,
          'pending_verification' => []
        },
        'business_type' => nil,
        'tos_acceptance' => {
          'ip' => nil,
          'date' => nil,
          'user_agent' => nil
        },
        'charges_enabled' => false,
        'payouts_enabled' => false,
        'business_profile' => {
          'mcc' => nil,
          'url' => nil,
          'name' => nil,
          'support_url' => nil,
          'support_email' => nil,
          'support_phone' => nil,
          'support_address' => nil,
          'product_description' => nil
        },
        'default_currency' => 'eur',
        'details_submitted' => false,
        'external_accounts' => {
          'url' => '/v1/accounts/acct_1IaKGiH5kQnfrFrG/external_accounts',
          'data' => [],
          'object' => 'list',
          'has_more' => false,
          'total_count' => 0
        }
      }
    end
    stripe_invoicing { false }
    stripe_account_link { 'premium' }

    trait :rise_up_access_token_details do
      rise_up_access_token_details do
        {
          'access_token' => 'random_access_token'
        }
      end
    end
    trait :with_fr_language do
      after(:create) do |gc|
        create(
          :global_configs_language,
          account: gc.account,
          language: create(:language, :fr),
          global_config: gc
        )
      end
    end

    trait :multilingual do
      after(:create) do |gc|
        create(
          :global_configs_language,
          account: gc.account,
          language: create(:language, :fr),
          global_config: gc
        )
        create(
          :global_configs_language,
          account: gc.account,
          language: create(:language, :en),
          global_config: gc
        )
      end
    end

    trait :with_search do
      enable_search { true }
    end

    trait :with_filters_on_homepage do
      show_filters_on_homepage { true }
    end

    trait :with_en_language do
      after(:create) do |gc|
        create(
          :global_configs_language,
          account: gc.account,
          language: create(:language, :en),
          global_config: gc
        )
      end
    end
    trait :en do
      default_locale { 'en' }
      backoffice_language { 'en' }
    end
  end
end
