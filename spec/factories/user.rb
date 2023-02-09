FactoryBot.define do
  factory :user do
    initialize_with { type.present? ? type.constantize.new : User.new }
    association :account
    email { FFaker::Internet.email }
    lms_email { FFaker::Internet.email }
    first_name { FFaker::Name.first_name }
    last_name { FFaker::Name.last_name }
    password { '123456' }
    password_confirmation { '123456' }
    type { 'Customer' }
    skip_password_validation { true }
    trait :with_registrations do
      registrations { build_list :registration, 3 }
    end

    trait :collaborator do
      type { 'Collaborator' }
    end

    trait :manager do
      type { 'Manager' }
    end

    trait :organization_owner do |_organization = nil|
      type { 'OrganizationOwner' }
    end

    trait :customer do
      type { 'Customer' }
    end
  end
end
