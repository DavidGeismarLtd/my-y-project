FactoryBot.define do
  factory :shop do
    association :account
    currency { 'EUR' }
    locale { 'fr' }
    current_month_revenue { 1000 }
    total_revenue { 10_000 }
  end
end
