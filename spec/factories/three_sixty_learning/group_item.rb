FactoryBot.define do
  factory :group_item, class: ThreeSixtyLearning::GroupItem do
    association :account
    group { create(:group, account:) }
    item { create(:session, account:) }
    trait :session_item do
      association :item, factory: :session
    end
    trait :program_item do
      association :item, factory: :program
    end
  end
end
