FactoryBot.define do
  factory :products_skill do
    association :product
    association :skill
  end
end
