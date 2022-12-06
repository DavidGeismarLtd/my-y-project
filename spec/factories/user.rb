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
    guest { false }
    type { 'Customer' }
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
      after(:create) do |organization_owner|
        create(
          :organization,
          organization_owner_id: organization_owner.id,
          account: organization_owner.account
        )
      end
    end

    trait :customer do
      type { 'Customer' }
    end
  end
end
