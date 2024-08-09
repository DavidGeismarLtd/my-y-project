FactoryBot.define do
  factory :categories_product do
    association :account
    category { association account: }
    product { association account: }
  end
end
