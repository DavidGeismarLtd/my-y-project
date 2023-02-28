FactoryBot.define do
  factory :moodle_course, class: Moodle::Course do
    association :account
    lms_data { {} }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
