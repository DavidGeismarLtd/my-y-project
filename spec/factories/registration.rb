FactoryBot.define do
  factory :registration do
    association :program
    association :user
    association :session
    
    start_date { 1.day.from_now }

    trait :open do
      end_date { 1.month.from_now }
    end

    trait :ended do
      start_date { 1.month.from_now }
      end_date { 1.day.ago }
    end

    trait :closed do
      closed_at { 1.hour.from_now }
    end
  end
end
