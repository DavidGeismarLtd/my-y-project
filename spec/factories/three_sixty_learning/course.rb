FactoryBot.define do
  factory :three_sixty_learning_course, class: ThreeSixtyLearning::Course do
    association :account
    lms_data { { key: 'value' }.to_json }
    lms_name { 'Super cool LMS title' }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
