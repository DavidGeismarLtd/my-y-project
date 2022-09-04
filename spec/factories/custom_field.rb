FactoryBot.define do
  factory :custom_field do
    association :account
    name { 'random_name' }
    lms_data { {} }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
