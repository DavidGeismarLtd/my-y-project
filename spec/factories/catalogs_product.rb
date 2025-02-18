FactoryBot.define do
  factory :catalogs_product do
    association :account
    catalog { association :catalog, account: }
    product { association :product, account: }
    account { catalog.account } 
  end
end
