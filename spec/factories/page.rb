FactoryBot.define do
  factory :page do
    association :account
    name { FFaker::Company.bs }
    description { FFaker::Company.bs }
    kind { FFaker::Company.bs }
  end
end
