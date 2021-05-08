FactoryBot.define do
  factory :product do
    association :account
    price_cents { (2000..5000).to_a.sample * 100 }

    trait :for_program do
      association :item, factory: :program
    end
  end
end
