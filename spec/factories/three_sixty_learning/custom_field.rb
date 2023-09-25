FactoryBot.define do
  factory :three_sixty_learning_custom_field, class: ThreeSixtyLearning::CustomField do
    association :account
    lms_name { 'random_name' }
    lms_data { { key: 'value' }.to_json }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
