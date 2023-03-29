FactoryBot.define do
  factory :category do
    name { FFaker::Code.ean }
    description { FFaker::Lorem.sentences(1).first }
    association :account
  end
end
