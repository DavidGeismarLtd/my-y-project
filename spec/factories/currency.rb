FactoryBot.define do
  factory :currency do
    name { 'Euro' }
    code { 'EUR' }
    country_code { 'EU' }
  end

  trait :eur do
    name { 'Euro' }
    code { 'EUR' }
    country_code { 'EU' }
  end

  trait :usd do
    name { 'US Dollar' }
    code { 'USD' }
    country_code { 'US' }
  end
end
