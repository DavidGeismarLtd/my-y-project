FactoryBot.define do
  factory :account do
    name { FFaker::Company.bs }
    stripe_payment_mode { 'test' }
    stripe_account_mode { 'live' }
    subdomain { 'subdomain' }
    auto_sync { true }
    domain { 'lvh.me' }
    lms_type { %w[moodle three_sixty_learning].sample }
    email { FFaker::Internet.email }
    # create a default currency
    after(:create) do |account|
      create(
        :accounts_currency,
        account:,
        currency: create(:currency),
        default: true
      )
    end

    trait :with_global_config_en do
      after(:create) do |account|
        create(
          :global_config,
          :en,
          account:,
          backoffice_language: 'en'
        )
      end
    end

    trait :moodle do
      lms_type { 'moodle' }
    end

    trait :rise_up do
      lms_type { 'rise_up' }
    end

    trait :three_sixty_learning do
      lms_type { 'three_sixty_learning' }
    end

    trait :with_fr_language do
      after(:create) do |account|
        fr = create(
          :language,
          code: 'fr',
          name: 'français'
        )
        create(
          :global_configs_language,
          account:,
          global_config: account.global_config,
          language: fr
        )
      end
    end

    trait :with_en_language do
      after(:create) do |account|
        en = create(
          :language,
          code: 'en',
          name: 'english'
        )
        create(
          :global_configs_language,
          account:,
          global_config: account.global_config,
          language: en
        )
      end
    end

    trait :with_global_config do
      after(:create) do |account|
        create(
          :global_config,
          account:
        )
      end
    end

    trait :with_page_and_fields do
      after(:create) do |account|
        account.create_page_and_fields
      end
    end

    trait :with_billing_detail do
      after(:create) do |account|
        create(
          :billing_detail,
          account:
        )
      end
    end

    trait :with_organizations do
      after(:create) do |account|
        create(
          :organization,
          account:
        )
      end
    end

    trait :with_shop do
      after(:create) do |account|
        create(
          :shop,
          account:
        )
      end
    end

    trait :with_app_style do
      after(:create) do |account|
        create(
          :app_style,
          account:
        )
      end
    end

    trait :with_enterprise_features do
      after(:create) do |account|
        app_option = create(
          :app_option,
          name: 'enterprise'
        )
        create(
          :app_options_subscription,
          app_option:,
          account:
        )
      end
    end
  end
end
