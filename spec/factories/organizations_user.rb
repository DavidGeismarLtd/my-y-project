FactoryBot.define do
  factory :organizations_user do
    association :organization
    association :user
  end
end
