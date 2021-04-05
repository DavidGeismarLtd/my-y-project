FactoryBot.define do
  factory :account do
    name { Faker::Company.bs }
    subdomain { 'random' }
    email { Faker::Internet.email }
  end
end
