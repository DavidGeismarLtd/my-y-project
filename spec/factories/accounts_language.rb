FactoryBot.define do
  factory :accounts_language do
    association :account
    language { association :language, account: }
    is_default { false }
  end
end
