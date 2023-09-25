FactoryBot.define do
  factory :argument do
    sequence(:identifier) { |n| "arg_#{n}" }
    association :account
    description { FFaker::Lorem.words(3).join }
  end
end
