# spec/factories/forced_revokation_links.rb
FactoryBot.define do
  factory :forced_revokation_link do
    forced_revokation_date { Date.current + 30.days }
    required_revokation_count { [1..10].sample }
    status { %w[unfullfilled fullfilled_by_manager auto_forced_fullfilled].sample }
    association :account
    organization { create(:organization, account:) }
    product { create(:product, account:) }
    subscription { create(:subscription, account:) }

    trait :unfullfilled do
      status { 'unfullfilled' }
    end

    trait :fullfilled_by_manager do
      status { 'fullfilled_by_manager' }
    end

    trait :auto_forced_fullfilled do
      status { 'auto_forced_fullfilled' }
    end
  end
end
