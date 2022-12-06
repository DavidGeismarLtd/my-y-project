FactoryBot.define do
  factory :argument do
    association :account
    description { FFaker::Lorem.sentences(4).join }
    icon { Argument::ICONS.values.first }
  end
end
