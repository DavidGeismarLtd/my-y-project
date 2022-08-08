FactoryBot.define do
  factory :account do
    name { Faker::Company.bs }
    stripe_payment_mode { 'test' }
    stripe_account_mode { 'live' }
    subdomain { 'random' }
    auto_sync { true }
    domain { 'lvh.me' }
    email { Faker::Internet.email }
    trait :with_global_config_en do
      after(:create) do |account|
        create(
          :global_config,
          :en,
          account: account,
          backoffice_language: 'en'
        )
      end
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
          global_config: account.global_config,
          language: en
        )
      end
    end

    trait :with_global_config do
      after(:create) do |account|
        create(
          :global_config,
          account: account
        )
      end
    end

    trait :with_billing_detail do
      after(:create) do |account|
        create(
          :billing_detail,
          account: account
        )
      end
    end

    trait :with_shop do
      after(:create) do |account|
        create(
          :shop,
          account: account
        )
      end
    end

    trait :with_app_style do
      after(:create) do |account|
        create(
          :app_style,
          account: account
        )
      end
    end

    trait :with_active_premium_plan do
      after(:create) do |account|
        create(
          :plans_subscription,
          account: account,
          plan: create(:plan, :premium)
        )
      end
    end

    trait :with_website do
      after(:create) do |account|
        app_option = create(
          :app_option
        )
        create(
          :app_options_subscription,
          app_option: app_option,
          account: account
        )
      end
    end
  end
end
