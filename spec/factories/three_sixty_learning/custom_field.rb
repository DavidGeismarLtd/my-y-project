FactoryBot.define do
  factory :three_sixty_learning_custom_field, class: ThreeSixtyLearning::CustomField do
    association :account
    name { 'random_name' }
    lms_data { {} }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
