FactoryBot.define do
  factory :organization_credit do
    association :organization
    association :account
    association :product
    status { 'valid' }

    trait :used do
      status { 'used' }
    end
  end
end
