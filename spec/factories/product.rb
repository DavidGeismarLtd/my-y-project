FactoryBot.define do
  factory :product do
    transient do
      account nil
    end
    sequence(:yunoo_title) { |n| "Formation #{n}" }
    learning_item { FactoryBot.build(:program, account: account) }
    price_cents { (2000..5000).to_a.sample * 100 }
    user_deactivation_period_in_days { 30 }
    stripe_product_description { 'random product description' }
    stripe_product_name { 'random product name' }
    trait :for_program do
      association :learning_item, factory: :program
    end
    trait(:without_callbacks) do
      after(:build) do
        Product.skip_callback(:save, :after, :sync_stripe_product_price, raise: false)
      end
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
