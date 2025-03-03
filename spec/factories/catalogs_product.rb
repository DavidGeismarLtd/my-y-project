FactoryBot.define do
  factory :catalogs_product do
    catalog { association :catalog, account: }
    product { association :product, account: }
    account { catalog.account } 
  end
end
