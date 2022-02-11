FactoryBot.define do
  factory :user do
    email { Faker::Internet.email }
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    password { '123456' }
    password_confirmation { '123456' }
    guest { false }
    trait :with_registrations do
      registrations { build_list :registration, 3 }
    end

    trait :is_guest do
      guest { true }
    end

    trait :customer do
      type { 'Customer' }
    end
  end
end
