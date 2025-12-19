# In your factory file

def build_price_tiers(evaluator, min_value)
  Array.new(evaluator.price_tiers_count) do |i|
    max_value = i == (evaluator.price_tiers_count - 1) ? nil : (min_value + evaluator.price_tier_range - 1)
    price_tier = build(:price_tier, min: min_value, max: max_value)
    min_value += evaluator.price_tier_range
    price_tier
  end
end

FactoryBot.define do
  factory :product do
    association :account
    author { build(:author, account:) }
    sequence(:yunoo_title) { |n| "Formation #{n}" }
    learning_item { nil }
    default_price_with_tax_cents { (2000..5000).to_a.sample * 100 }
    default_price_without_tax_cents { (2000..5000).to_a.sample * 100 }
    stripe_live_product_id { 'stripe_live_product_id' }
    # true test products on staging stripe account
    stripe_test_product_id { 'prod_MtDCZsqdup6rmp' }
    stripe_test_price_id { 'price_1M9QlxAR2BXLFdw0iCX3ubNU' }

    stripe_live_price_id { nil }
    sessions_selection_mode { nil }
    product_access_period_in_days { 30 }
    stripe_product_description { FFaker::Lorem.sentences(1).first }
    paystack_product_description { FFaker::Lorem.sentences(1).first }
    paystack_product_name { FFaker::Lorem.sentences(1).first }
    price_recurring_interval { 'month' }
    stripe_product_name { FFaker::Lorem.sentences(1).join }
    slug { |n| "slug-#{n}" }
    price_cents_currencies { [] }
    price_tiers { [] }
    allow_online_payment { true }
    activation_date { nil }

    transient do
      catalogs { [] }
    end

    # after(:build) do |product, evaluator|
    #   product.catalogs.each do |catalog|
    #     catalog.catalogs_products.build(product:, catalog:, account: product.account) # This assumes the join model is called catalogs_products
    #   end
    # end

    # after(:create) do |product, evaluator|
    #   evaluator.catalogs.each do |catalog|
    #     product.catalogs << catalog
    #   end
    # end

    after(:build) do |product, _evaluator|
      product.publication_status = (product.publication_status || product.account.available_languages_codes.each_with_object({}) do |lang_code, hash|
                                      hash[lang_code.to_s] = [true, false].sample
                                    end)
    end

    TRANSLATABLE_FIELDS = %i[
      yunoo_title
      description
      short_description
      prerequisites
      goals
      headline
    ].freeze

    after(:build) do |product, evaluator|
      overrides = evaluator.instance_variable_get(:@overrides)
      # creates price_cents_currencies if account has is multicurrency
      account = product.account
      product.account.available_languages_codes.each do |lang_code|
        # translatable attributes for each lang_code
        Mobility.with_locale(lang_code) do
          product.yunoo_title = if overrides.has_key?("yunoo_title_#{lang_code}".to_sym)
                                  overrides["yunoo_title_#{lang_code}".to_sym]
                                else
                                  "#{evaluator.yunoo_title} - #{lang_code}"
                                end
          product.description = if overrides.has_key?("description_#{lang_code}".to_sym)
                                  overrides["description_#{lang_code}".to_sym]
                                else
                                  "Description #{lang_code}"
                                end
          product.short_description = if overrides.has_key?("short_description_#{lang_code}".to_sym)
                                        overrides["short_description_#{lang_code}".to_sym]
                                      else
                                        "Short Description #{lang_code}"
                                      end
          product.prerequisites = if overrides.has_key?("prerequisites_#{lang_code}".to_sym)
                                    overrides["prerequisites_#{lang_code}".to_sym]
                                  else
                                    "Prerequisites #{lang_code}"
                                  end
          product.goals = if overrides.has_key?("goals_#{lang_code}".to_sym)
                            overrides["goals_#{lang_code}".to_sym]
                          else
                            "Goals #{lang_code}"
                          end
          product.headline = if overrides.has_key?("headline_#{lang_code}".to_sym)
                               overrides["headline_#{lang_code}".to_sym]
                             else
                               "Headline #{lang_code}"
                             end
        end
      end
    end

    trait :with_price_tiers do
      transient do
        price_tiers_count { 3 }
        price_tier_range { 10 } # The range between min and max for each tier
      end
      after(:build) do |product, evaluator|
        min_value = 1
        product.price_tiers = build_price_tiers(evaluator, min_value)
      end
    end

    trait :with_default_price do
      default_price_with_tax_cents { (200..500).to_a.sample * 100 }
      default_price_without_tax_cents { (200..500).to_a.sample * 100 }
    end

    trait :with_acquisition_mode_subscription do
      acquisition_mode { 'subscription' }
      price_recurring_interval { 'month' }
      with_default_price
      # create a product with suscription
    end

    trait :with_acquisition_mode_payment do
      acquisition_mode { 'payment' }
      with_default_price
    end

    trait :with_acquisition_mode_free do
      acquisition_mode { 'free' }
    end

    trait :with_acquisition_mode_tiered_with_subscription do
      acquisition_mode { 'tiered_with_subscription' }
      price_recurring_interval { 'month' }
      with_price_tiers
    end

    trait :with_acquisition_mode_tiered do
      acquisition_mode { 'tiered' }
      with_price_tiers
    end

    trait :published do
      after(:build) do |product, _evaluator|
        # if publication_status is given in the factory, use it
        product.publication_status = product.account.available_languages_codes.each_with_object({}) do |lang_code, hash|
          hash[lang_code.to_s] = true
        end
      end
    end

    trait :draft do
      after(:build) do |product, _evaluator|
        # if publication_status is given in the factory, use it
        product.publication_status = product.account.available_languages_codes.each_with_object({}) do |lang_code, hash|
          hash[lang_code.to_s] = false
        end
      end
    end

    trait :published_in_fr do
      publication_status  { { fr: true } }
    end

    trait :published_in_en do
      publication_status  { { en: true } }
    end

    trait :published_in_fr_and_en do
      publication_status { { en: true, fr: true } }
    end

    trait :automatic_earliest_start_date_with_future_end_date do
      sessions_selection_mode { 'automatic_earliest_start_date_with_future_end_date' }
    end

    trait :automatic_next_earliest_future_start_date do
      sessions_selection_mode { 'automatic_next_earliest_future_start_date' }
    end

    trait :display_sessions_with_future_end_date do
      sessions_selection_mode { 'display_sessions_with_future_end_date' }
    end

    trait :display_sessions_with_future_start_date do
      sessions_selection_mode { 'display_sessions_with_future_start_date' }
    end

    trait :custom do
      sessions_selection_mode { 'custom' }
    end

    trait :for_program do
      association :learning_item, factory: :program
    end

    trait :test_payment_mode do
      payment_mode { 'test' }
    end

    trait :live_payment_mode do
      payment_mode { 'live' }
    end

    trait :with_price_cents_curencies_in_usd do
      price_cents_currencies do
        [
          build(:product_price, currency: 'USD', price_without_tax_cents: 1000, price_with_tax_cents: 1200)
        ]
      end
    end

    trait(:without_callbacks) do
      after(:build) do
        Product.skip_callback(:save, :after, :sync_stripe_product_price, raise: false)
      end
    end

    trait :free do
      acquisition_mode { 'free' }
    end

    trait :with_moodle_course do
      after(:build) do |product|
        moodle_course = create(
          :moodle_course,
          account: product.account
        )
        product.learning_item = moodle_course
      end
    end

    trait :with_program do
      after(:build) do |product|
        program = create(
          :three_sixty_learning_program,
          account: product.account
        )
        product.learning_item = program
      end
    end

    trait :with_rise_up_training do
      after(:build) do |product|
        training = create(
          :rise_up_training,
          account: product.account
        )
        product.learning_item = training
      end
    end

    trait :with_training_with_future_start_date_session_groups do
      after(:build) do |product|
        training = create(
          :rise_up_training,
          :with_future_start_date_session_groups,
          account: product.account
        )
        product.learning_item = training
      end
    end

    trait :with_program_with_future_start_date_sessions do
      after(:build) do |product|
        program = create(
          :three_sixty_learning_program,
          :with_future_start_date_sessions,
          account: product.account
        )
        product.learning_item = program
      end
    end
  end
end
