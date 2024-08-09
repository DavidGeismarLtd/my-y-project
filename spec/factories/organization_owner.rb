FactoryBot.define do
  factory :organization_owner do
    association :account
    association :organization
    email = FFaker::Internet.email
    email { email }
    lms_email { email }
    first_name { FFaker::Name.first_name }
    last_name { FFaker::Name.last_name }
    password { '123456' }
    password_confirmation { '123456' }
    type { 'OrganizationOwner' }
    onboarding_tour_completed { true }
  end
end
