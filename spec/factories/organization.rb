FactoryBot.define do
  factory :organization do
    association :account
    organization_owner_id { 1 }
    name { FFaker::Company.name }
  end
end
