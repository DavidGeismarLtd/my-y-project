FactoryBot.define do
  factory :group_item, class: ThreeSixtyLearning::GroupItem do
    association :account
    association :group
    trait :session_item do
      association :item, factory: :session
    end
    trait :program_item do
      association :item, factory: :program
    end
  end
end
