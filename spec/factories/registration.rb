FactoryBot.define do
  factory :registration do
    association :user
    association :session
    trait :open do
      after(:build) do |registration|
        registration.session = create(
          :session,
          :open_for_registrations
        )
      end
    end

    trait :closed do
      closed_at { 1.hour.from_now }
    end
  end
end
