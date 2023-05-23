FactoryBot.define do
  factory :three_sixty_learning_group_item, class: ThreeSixtyLearning::GroupItem do
    association :account
    group { create(:three_sixty_learning_group, account:) }
    item { create(:three_sixty_learning_session, account:) }
    trait :session_item do
      association :item, factory: :session
    end
    trait :program_item do
      association :item, factory: :program
    end
  end
end
