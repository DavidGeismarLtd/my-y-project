FactoryBot.define do
  factory :payment_transaction do
    association :account
    association :shop
    amount { 100_000 }
    # stripe payment in
  end
end
