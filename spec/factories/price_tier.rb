FactoryBot.define do
  factory :price_tier do
    parent { build(:product, account: build(:account)) }
    min { 1 }
    max { 10 }
    price_without_tax_cents { (200..500).to_a.sample * 100 }
    price_with_tax_cents { ((200..500).to_a.sample * 100) + 10_000 }
  end
end
