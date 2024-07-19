FactoryBot.define do
  factory :organization do
    association :account
    # organization_owner_id { 1 }
    name { FFaker::Company.name }
    email { FFaker::Internet.email }
    phone { FFaker::PhoneNumber.phone_number }

    after(:build) do |organization|
      account = organization.account
      default_catalog = account.default_catalog
      organization.catalog = default_catalog || create(:catalog, account: organization.account,
                                                                 is_default: true)
    end

    trait :with_billing_detail do
      after(:create) do |organization|
        create(:billing_detail, billable: organization, account: organization.account)
      end
    end

    trait :with_organization_owner do
      after(:create) do |organization|
        organization_owner = create(:organization_owner, organization:, account: organization.account)
        organization.organization_owner = organization_owner
        organization.save
      end
    end
  end
end
