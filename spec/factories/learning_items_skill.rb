FactoryBot.define do
  factory :learning_items_skill do
    association :account
    association :learning_item
    association :skill
  end
end
