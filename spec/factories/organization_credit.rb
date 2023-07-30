FactoryBot.define do
  factory :organization_credit do
    association :account
    organization { create(:organization, account:) }
    product { create(:product, account:) }
    status { 'valid' }
    kind { 'product' }
    swappable { false }
    trait :used do
      status { 'used' }
    end

    trait :with_subscription do
      subscription { create(:subscription, account:) }
    end

    trait :unversal do
      kind { 'universal' }
    end

    trait :swappable do
      swappable { true }
    end
  end
end
