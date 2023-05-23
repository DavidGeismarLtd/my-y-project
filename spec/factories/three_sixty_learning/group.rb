FactoryBot.define do
  factory :three_sixty_learning_group, class: ThreeSixtyLearning::Group do
    association :account
    lms_data { { _id: 'random-id' } }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
