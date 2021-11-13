FactoryBot.define do
  factory :skill do
    association :account
    lms_data { {} }
    yunoo_name { Faker::String.random(length: 4) }
  end
end
