FactoryBot.define do
  factory :course, class: ThreeSixtyLearning::Course do
    association :account
    lms_data { {} }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
