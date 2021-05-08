FactoryBot.define do
  factory :plan do
    trait :premium do
      name { 'premium' }
      price_cents { 299 * 100 }
    end

    trait :essential do
      name { 'essential' }
      price_cents { 199 * 100 }
    end

    trait :basic do
      name { 'basic' }
      price_cents { 99 * 100 }
    end
  end
end
