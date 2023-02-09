FactoryBot.define do
  factory :ticket do
    association :account
    association :product
    first_name { FFaker::Name.first_name }
    last_name { FFaker::Name.last_name }
    email { FFaker::Internet.email }
    message { FFaker::Company.bs }
  end
end
