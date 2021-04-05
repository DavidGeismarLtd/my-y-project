FactoryBot.define do
  factory :plan do
    trait :premium do
      name { 'premium' }
      price_in_cents { 299 * 100 }
    end

    trait :essential do
      name { 'essential' }
      price_in_cents { 199 * 100 }
    end

    trait :basic do
      name { 'basic' }
      price_in_cents { 99 * 100 }
    end
  end
end
