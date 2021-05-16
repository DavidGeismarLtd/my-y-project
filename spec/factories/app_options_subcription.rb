FactoryBot.define do
  factory :app_options_subscription do
    association :account
    association :app_option
    trait :active do
      status { 'active' }
    end
  end
end
