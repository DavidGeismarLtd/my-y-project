FactoryBot.define do
  factory :account do
    name { Faker::Company.bs }
    subdomain { 'random' }
    domain { 'lvh.me' }
    email { Faker::Internet.email }

    trait :with_active_premium_plan do
      after(:create) do |account|
        create(
          :plans_subscription,
          account: account,
          plan: create(:plan, :premium)
        )
      end
    end
  end
end
