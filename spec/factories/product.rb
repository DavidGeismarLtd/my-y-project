FactoryBot.define do
  factory :product do
    price_in_cents { (2000..5000).to_a.sample * 100 }
  end
end
