FactoryBot.define do
  factory :page do
    name { Faker::Company.bs }
    description { Faker::Company.bs }
    kind { Faker::Company.bs }
  end
end
