FactoryBot.define do
  factory :organization_credit do
    association :account
    organization { create(:organization, account:) }
    product { create(:product, account:) }
    subscription { create(:subscription, account:) }
    status { 'valid' }

    trait :used do
      status { 'used' }
    end
  end
end
