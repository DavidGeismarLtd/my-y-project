# spec/factories/customers.rb
FactoryBot.define do
  factory :customer do
    association :account
    email { FFaker::Internet.email }
    first_name { FFaker::Name.first_name }
    last_name { FFaker::Name.last_name }
    password { 'password' }
    lms_email { FFaker::Internet.email }
    type { 'Customer' }

    trait :with_billing_detail do
      after(:create) do |customer|
        create(:billing_detail, billable: customer, account: customer.account)
      end
    end

    trait :with_custom_fields do
      after(:create) do |customer|
        create(:yunoo_custom_field_value, entity: customer, account: customer.account)
      end
    end
  end
end
