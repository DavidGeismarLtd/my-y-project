FactoryBot.define do
  factory :transaction do
    association :account
    association :shop
    amount { 100_000 }
    # stripe payment in
  end
end
