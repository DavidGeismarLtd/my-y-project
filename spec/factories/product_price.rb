FactoryBot.define do
  factory :product_price do
    parent { build(:product, account: build(:account)) }
    currency { 'EUR' }
    price_without_tax_cents { 40.0 }
    price_with_tax_cents { 48.0 }
  end
end
