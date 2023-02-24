FactoryBot.define do
  factory :argument do
    association :account
    description { FFaker::Lorem.words(3).join }
  end
end
