FactoryBot.define do
  factory :product do
    # transient do
    #   account nil
    # end
    association :account
    sequence(:yunoo_title) { |n| "Formation #{n}" }
    learning_item { FactoryBot.build(:program, account:) }
    price_cents { (2000..5000).to_a.sample * 100 }
    price_without_tax_cents { (2000..5000).to_a.sample * 100 }
    stripe_live_product_id { 'stripe_live_product_id' }
    stripe_test_product_id { 'stripe_test_product_id' }
    user_deactivation_period_in_days { 30 }
    stripe_product_description { FFaker::Lorem.sentences(1).first }
    stripe_product_name { FFaker::Lorem.sentences(4).join }
    short_description { FFaker::Lorem.sentences(1).first }
    description { FFaker::Lorem.paragraphs(4).join(', ') }
    prerequisites { FFaker::Lorem.paragraphs(4).join(', ') }
    goals { FFaker::Lorem.paragraphs(4).join(', ') }
    headline { FFaker::Lorem.words(2).join }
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
