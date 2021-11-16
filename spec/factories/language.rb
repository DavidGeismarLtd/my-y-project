FactoryBot.define do
  factory :language do
    code { Faker::Name.unique.name }
    name { Faker::Name.unique.name }
  end
end
