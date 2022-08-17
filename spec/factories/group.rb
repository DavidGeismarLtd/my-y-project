FactoryBot.define do
  factory :group do
    association :account
    lms_data { '{}' }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
