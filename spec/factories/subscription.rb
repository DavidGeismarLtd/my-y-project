FactoryBot.define do
  factory :subscription do
    association :account
    payment_transaction { create(:payment_transaction, account:) }
    user { create(:user, account:) }
    cancel_at { nil }
    canceled_at { nil }
    current_period_end { Date.today + 10.days }
    current_period_start { Date.today - 10.days }
    start_date { nil }
    status { 'active' }
    stripe_id { 'stripe_subscription_id' }
    stripe_data do
      # TODO
      {}
    end
    trait :with_registrations do
      transient do
        registrations_count { 2 }
      end

      after(:create) do |subscription, evaluator|
        create_list(:registration, evaluator.registrations_count, subscription:, account: subscription.account)
      end
    end
  end
end
