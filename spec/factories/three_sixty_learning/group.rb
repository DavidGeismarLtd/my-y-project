FactoryBot.define do
  factory :group, class: ThreeSixtyLearning::Group do
    association :account
    lms_data { '{}' }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
