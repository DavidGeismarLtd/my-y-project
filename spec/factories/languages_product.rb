FactoryBot.define do
  factory :languages_product do
    association :language
    association :product
  end
end
