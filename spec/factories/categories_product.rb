FactoryBot.define do
  factory :categories_product do
    association :account
    association { :category }
    association :product
  end
end
