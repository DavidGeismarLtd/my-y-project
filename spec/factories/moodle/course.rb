FactoryBot.define do
  factory :moodle_course, class: Moodle::Course do
    association :account
    lms_name { 'Super cool LMS title' }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
    lms_data do
      {
        name: lms_name,
        id: lms_id
      }.to_json
    end
  end
end
