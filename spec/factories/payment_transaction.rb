FactoryBot.define do
  factory :payment_transaction do
    association :user
    association :shop
    association :account
    stripe_event
    amount { 100_000 }
    # stripe payment in
  end
end
