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
    # create a default currency + default language
    # after(:create) do |account|
    #   create(
    #     :accounts_currency,
    #     account:,
    #     currency: create(:currency, :eur),
    #     default: true
    #   )
    #   create(
    #     :accounts_language,
    #     account:,
    #     language: create(:language, :fr),
    #     is_default: true
    #   )
    # end

    trait :with_default_currency_eur do
      after(:create) do |account|
        create(
          :accounts_currency,
          account:,
          currency: create(:currency, :eur),
          default: true
        )
      end
    end

    trait :with_currency_eur do
      after(:create) do |account|
        create(
          :accounts_currency,
          account:,
          currency: create(:currency, :eur),
          default: false
        )
      end
    end

    trait :with_currency_usd do
      after(:create) do |account|
        create(
          :accounts_currency,
          account:,
          currency: create(:currency, :usd),
          default: false
        )
      end
    end

    trait :with_default_currency_usd do
      after(:create) do |account|
        create(
          :accounts_currency,
          account:,
          currency: create(:currency, :usd),
          default: true
        )
      end
    end

    trait :with_default_language_fr do
      after(:create) do |account|
        create(
          :accounts_language,
          account:,
          language: create(:language, :fr),
          is_default: true
        )
      end
    end

    trait :with_default_language_en do
      after(:create) do |account|
        create(
          :accounts_language,
          account:,
          language: create(:language, :en),
          is_default: true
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

    trait :multilingual do
      after(:create) do |gc|
        create(
          :accounts_language,
          language: create(:language, :fr),
          global_config: gc
        )
        create(
          :accounts_language,
          language: create(:language, :en),
          global_config: gc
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
          :accounts_language,
          account:,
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
          :accounts_language,
          account:,
          language: en
        )
      end
    end

    trait :with_fr_language do
      after(:create) do |account|
        fr = create(
          :language,
          code: 'fr',
          name: 'french'
        )
        create(
          :accounts_language,
          account:,
          language: fr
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
        account.create_pages_and_fields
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
