FactoryBot.define do
  factory :skill do
    association :account
    lms_data { {} }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
    yunoo_name { 'skill_test' }
  end
end
