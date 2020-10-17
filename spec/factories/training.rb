FactoryBot.define do
  factory :program do
    sequence(:title) { |n| "Formation #{n}" }
    association :author
    association :category
    headline { Faker::Company.bs }
    description { Faker::Company.bs }
    price_in_cents { (2000..5000).to_a.sample * 100 }
    duration_in_hours { (5..50).to_a.sample }
  end
end
