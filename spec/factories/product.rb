FactoryBot.define do
  factory :product do
    association :account
    association :learning_item, factory: :session
    price_cents { (2000..5000).to_a.sample * 100 }
    user_deactivation_period_in_days { 30 }
    trait :for_program do
      association :learning_item, factory: :program
    end
  end
end
