FactoryBot.define do
  factory :category do
    name { FFaker::Code.ean }
    description { FFaker::Lorem.sentences(1).first }
    sequence(:identifier) { |n| "identifier-#{n}" }
    association :account
  end
end
