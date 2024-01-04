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

    # Traits for different learning items
    trait :with_three_sixty_learning_program do
      association :learning_item, factory: :three_sixty_learning_program
    end

    trait :with_three_sixty_learning_path do
      association :learning_item, factory: :three_sixty_learning_path
    end

    trait :with_three_sixty_learning_session do
      association :learning_item, factory: :three_sixty_learning_session
    end

    trait :with_three_sixty_learning_path_session do
      association :learning_item, factory: :three_sixty_learning_path_session
    end

    trait :with_three_sixty_learning_group do
      association :learning_item, factory: :three_sixty_learning_group
    end

    trait :with_moodle_course do
      association :learning_item, factory: :moodle_course
    end

    trait :with_rise_up_training do
      association :learning_item, factory: :rise_up_training
    end

    trait :with_rise_up_session_group do
      association :learning_item, factory: :rise_up_session_group
    end

    trait :with_rise_up_group do
      association :learning_item, factory: :rise_up_group
    end

    trait :with_yunoo_path do
      association :learning_item, factory: :yunoo_path
    end

    trait :with_yunoo_course do
      association :learning_item, factory: :yunoo_course
    end

    # INSERT_NEW_LEARNING_ITEM_TRAIT
  end
end
