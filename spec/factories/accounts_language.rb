FactoryBot.define do
  factory :accounts_language do
    association :account
    association :language
    is_default { false }
  end
end
