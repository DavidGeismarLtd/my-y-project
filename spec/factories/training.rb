FactoryBot.define do
  factory :training do
    sequence(:title) { |n| "Formation #{n}" }
    association :trainer
    association :category
    headline { Faker::Company.bs }
    description { Faker::Company.bs }
    price_in_cents { (2000..5000).to_a.sample * 100 }
    duration_in_hours { (5..50).to_a.sample }
  end
end
