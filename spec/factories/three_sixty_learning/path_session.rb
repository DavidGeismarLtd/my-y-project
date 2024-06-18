FactoryBot.define do
  factory :three_sixty_learning_path_session, class: ThreeSixtyLearning::PathSession do
    association :path, factory: :three_sixty_learning_path
    association :account
    sequence(:lms_id) { |n| "lms_id-#{n}" }
    lms_data { { '_id' => 'randomId' } }
    lms_name { 'name of session from LMS' }
    start_date { 1.day.from_now }
    end_date { 1.month.from_now }
    trait :with_group_item do
      after(:create) do |session|
        create(
          :three_sixty_learning_group_item,
          account: session.account,
          item_type: 'Session',
          item_id: session.id
        )
      end
    end

    trait :with_group_item do
      after(:create) do |session|
        create(
          :three_sixty_learning_group_item,
          account: session.accout,
          item_type: 'Session',
          item_id: session.id
        )
      end
    end

    trait :with_group_item do
      after(:create) do |session|
        create(
          :three_sixty_learning_group_item,
          account: session.accout,
          item_type: 'Session',
          item_id: session.id
        )
      end
    end

    trait :with_group_item do
      after(:create) do |session|
        create(
          :three_sixty_learning_group_item,
          account: session.accout,
          item_type: 'Session',
          item_id: session.id
        )
      end
    end

    trait :with_future_start_date_and_end_date do
      start_date { 1.day.from_now }
      end_date { 1.month.from_now }
      lms_data do
        {
          startDate: 1.day.from_now.iso8601(3),
          endDate: 1.month.from_now.iso8601(3)
        }
      end
    end

    trait :with_passed_start_date_and_future_end_date do
      start_date { 1.day.ago }
      end_date { 1.month.from_now }
      lms_data do
        {
          startDate: 1.day.ago.iso8601(3),
          endDate: 1.month.from_now.iso8601(3)
        }
      end
    end
    trait :passed do
      start_date { 1.month.ago }
      end_date { 1.day.ago }
      lms_data do
        {
          startDate: 1.month.ago.iso8601(3),
          endDate: 1.day.ago.iso8601(3)
        }
      end
    end

    trait :open_for_registrations do
      start_date { 1.day.from_now }
      end_date { 1.month.from_now }
      lms_data do
        {
          startDate: 1.day.from_now.iso8601(3),
          endDate: 1.month.from_now.iso8601(3)
        }
      end
    end

    trait(:ended) do
      end_date { 1.day.ago }
      lms_data do
        { endDate: 1.day.ago }
      end
    end
  end
end
