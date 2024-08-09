FactoryBot.define do
  factory :app_options_subscription do
    association :account
    app_option { association :app_option, account: }
    trait :active do
      status { 'active' }
    end
  end
end
