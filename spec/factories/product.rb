FactoryBot.define do
  factory :product do
    # transient do
    #   account nil
    # end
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
    user_deactivation_period_in_days { 30 }
    stripe_product_description { FFaker::Lorem.sentences(1).first }
    price_recurring_interval { 'month' }
    stripe_product_name { FFaker::Lorem.sentences(1).join }
    short_description { FFaker::Lorem.sentences(1).first }
    description { FFaker::Lorem.paragraphs(4).join(', ') }
    prerequisites { FFaker::Lorem.paragraphs(4).join(', ') }
    goals { FFaker::Lorem.paragraphs(4).join(', ') }
    headline { FFaker::Lorem.words(2).join }
    publication_status { { en: true, fr: true } }
    price_cents_currencies { {} }

    trait :published_in_fr do
      { fr: true }
    end

    trait :published_in_en do
      { en: true }
    end

    trait :published_in_fr_and_en do
      { en: true, fr: true }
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
      stripe_payment_mode { 'test' }
    end

    trait :live_payment_mode do
      stripe_payment_mode { 'live' }
    end

    trait :with_price_cents_curencies_in_usd do
      price_cents_currencies do
        {
          'USD' => {
            'price_without_tax_cents' => 1000,
            'price_with_tax_cents' => 1200
          }
        }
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
