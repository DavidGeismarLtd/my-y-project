FactoryBot.define do
  factory :group, class: ThreeSixtyLearning::Group do
    association :account
    lms_data { { _id: 'random-id' } }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
