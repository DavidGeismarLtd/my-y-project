FactoryBot.define do
  factory :price_tier do
    parent { build(:product, account: build(:account)) }
    currency { 'EUR' }
    min { 1 }
    max { 10 }
    price_without_tax_cents { 40.0 }
    price_with_tax_cents { 48.0 }
  end
end
