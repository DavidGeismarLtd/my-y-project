FactoryBot.define do
  factory :page do
    association :account
    name { Faker::Company.bs }
    description { Faker::Company.bs }
    kind { Faker::Company.bs }
  end
end
