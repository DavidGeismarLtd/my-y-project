FactoryBot.define do
  factory :product do
    transient do
      account nil
    end
    learning_item { FactoryBot.build(:program, account: account) }
    price_cents { (2000..5000).to_a.sample * 100 }
    user_deactivation_period_in_days { 30 }
    trait :for_program do
      association :learning_item, factory: :program
    end

    after(:build) { Product.skip_callback(:save, :after, :create_or_update_stripe_product, raise: false) }

    trait :with_program do
      after(:create) do |_product|
        create(
          :product,
          learning_item: program,
          account: program.account
        )
      end
    end
  end
end
