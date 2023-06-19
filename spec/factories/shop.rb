FactoryBot.define do
  factory :shop do
    association :account
    current_month_revenue { 1000 }
    total_revenue { 10_000 }
  end
end
