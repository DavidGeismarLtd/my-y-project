FactoryBot.define do
  factory :argument do
    association :account
    description { Faker::Lorem.words(number: 4) }
    icon { Argument::ICONS.values.first }
  end
end
