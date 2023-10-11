FactoryBot.define do
  factory :skill, class: Skill do
    association :account
    lms_data { {} }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
    sequence(:identifier) { |n| "identifier-#{n}" }
    yunoo_name { 'skill_test' }
  end
end
