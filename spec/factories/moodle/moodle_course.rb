FactoryBot.define do
  factory :moodle_course, class: Moodle::Course do
    association :account
    lms_data { {} }
    lms_name { 'Super cool LMS title' }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
