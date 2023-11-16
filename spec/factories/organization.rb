FactoryBot.define do
  factory :organization do
    association :account
    # organization_owner_id { 1 }
    name { FFaker::Company.name }
    email { FFaker::Internet.email }
    phone { FFaker::PhoneNumber.phone_number }
    trait :with_organization_owner do
      after(:create) do |organization|
        organization_owner = create(:organization_owner, organization:, account: organization.account)
        organization.organization_owner = organization_owner
        organization.save
      end
    end
  end
end
