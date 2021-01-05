FactoryBot.define do
  factory :user do
    email { Faker::Internet.email }
    admin { Faker::Boolean.boolean }
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    password { '123456' }
    password_confirmation { '123456' }
    trait :admin do
      admin { true }
    end
    trait :with_registrations do
      registrations { build_list :registration, 3 }
    end
  end
end
