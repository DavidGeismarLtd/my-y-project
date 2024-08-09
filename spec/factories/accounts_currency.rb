FactoryBot.define do
  factory :accounts_currency do
    association :account
    currency { association :currency, account: }
    default { true }
  end
end
