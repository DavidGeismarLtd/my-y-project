# spec/factories/forced_revokation_links.rb
FactoryBot.define do
  factory :forced_revokation_link do
    expiration_date { Date.current + 30.days }
    required_revokation_count { Faker::Number.between(from: 1, to: 10) }
    status { %w[active fullfilled].sample }
    association :account
    association :organization
    association :product

    trait :fullfilled do
      status { 'fullfilled' }
    end

    trait :active do
      status { 'active' }
    end
  end
end
