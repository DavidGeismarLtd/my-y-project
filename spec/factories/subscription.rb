FactoryBot.define do
  factory :subscription do
    association :account
    association :payment_transaction
    association :user
    cancel_at { nil }
    canceled_at { nil }
    current_period_end { nil }
    current_period_start { nil }
    start_date { nil }
    status { 'active' }
    stripe_id { 'stripe_subscription_id' }
    stripe_data do
      # TODO
      {}
    end
  end
end
