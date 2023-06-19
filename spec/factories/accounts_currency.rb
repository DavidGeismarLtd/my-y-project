FactoryBot.define do
  factory :accounts_currency do
    association :account
    association :currency
    default { true }
  end
end
