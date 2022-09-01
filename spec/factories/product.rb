FactoryBot.define do
  factory :product do
    # transient do
    #   account nil
    # end
    association :account
    sequence(:yunoo_title) { |n| "Formation #{n}" }
    learning_item { FactoryBot.build(:program, account: account) }
    price_cents { (2000..5000).to_a.sample * 100 }
    price_without_tax_cents { (2000..5000).to_a.sample * 100 }
    stripe_live_product_id { 'stripe_live_product_id' }
    stripe_test_product_id { 'stripe_test_product_id' }
    user_deactivation_period_in_days { 30 }
    stripe_product_description { Faker::Lorem.sentences(number: 1) }
    stripe_product_name { Faker::Lorem.words(number: 4) }
    short_description { Faker::Lorem.sentences(number: 1) }
    description { Faker::Lorem.paragraphs(number: 4).join(', ') }
    prerequisites { Faker::Lorem.paragraphs(number: 4).join(', ') }
    goals { Faker::Lorem.paragraphs(number: 4).join(', ') }
    headline { Faker::Lorem.words(number: 2) }
    publication_status { 'published' }
    trait :for_program do
      association :learning_item, factory: :program
    end

    trait :test_payment_mode do
      stripe_payment_mode { 'test' }
    end

    trait :live_payment_mode do
      stripe_payment_mode { 'live' }
    end

    trait(:without_callbacks) do
      after(:build) do
        Product.skip_callback(:save, :after, :sync_stripe_product_price, raise: false)
      end
    end

    trait :free do
      stripe_checkout_mode { 'free' }
    end

    trait :with_program do
      after(:build) do |product|
        program = create(
          :program,
          account: product.account
        )
        product.learning_item = program
      end
    end
  end
end
