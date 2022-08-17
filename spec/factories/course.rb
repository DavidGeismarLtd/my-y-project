FactoryBot.define do
  factory :course do
    association :account
    lms_data { {} }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
