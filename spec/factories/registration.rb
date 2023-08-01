FactoryBot.define do
  factory :registration do
    association :account
    subscription { nil }
    user { create(:user, account:) }
    last_revoked_at { nil }
    last_granted_at { nil }
    access_status { nil }
    trait :open do
      after(:build) do |registration|
        registration.session = create(
          :three_sixty_learning_session,
          :open_for_registrations
        )
      end
    end

    trait :with_access_history_granted do
      after(:create) do |registration|
        create(:access_history, :granted, registration:, account: registration.account)
      end
    end

    trait :granted do
      access_status { 'granted' }
    end

    trait :revoked do
      access_status { 'revoked' }
    end

    trait :with_subscription do
      subscription { create(:subscription, account:) }
    end
    trait :closed do
      closed_at { 1.hour.from_now }
    end
  end
end
