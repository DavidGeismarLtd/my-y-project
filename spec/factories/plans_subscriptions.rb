FactoryBot.define do
  factory :plans_subscription do
    association :plan
    association :account
    trait :active do
      status { 'active' }
    end
  end
end
