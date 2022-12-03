FactoryBot.define do
  factory :user do
    association :account
    email = FFaker::Internet.email
    email { email }
    lms_email { email }
    first_name { FFaker::Name.first_name }
    last_name { FFaker::Name.last_name }
    password { '123456' }
    password_confirmation { '123456' }
    guest { false }
    trait :with_registrations do
      registrations { build_list :registration, 3 }
    end

    trait :is_guest do
      guest { true }
    end

    trait :collaborator do
      type { 'Collaborator' }
      association :organization
    end

    trait :organization_owner do
      type { 'OrganizationOwner' }
      association :organization
    end

    trait :customer do
      type { 'Customer' }
    end
  end
end
