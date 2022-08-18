FactoryBot.define do
  factory :session do
    association :program
    association :account
    sequence(:lms_id) { |n| "lms_id-#{n}" }
    lms_data { { '_id' => 'randomId' } }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
    trait :with_group_item do
      after(:create) do |session|
        create(
          :group_item,
          account: session.account,
          item_type: 'Session',
          item_id: session.id
        )
      end
    end

    trait :with_group_item do
      after(:create) do |session|
        create(
          :group_item,
          account: session.accout,
          item_type: 'Session',
          item_id: session.id
        )
      end
    end

    trait :with_group_item do
      after(:create) do |session|
        create(
          :group_item,
          account: session.accout,
          item_type: 'Session',
          item_id: session.id
        )
      end
    end

    trait :with_group_item do
      after(:create) do |session|
        create(
          :group_item,
          account: session.accout,
          item_type: 'Session',
          item_id: session.id
        )
      end
    end

    trait :with_future_start_date_and_end_date do
      lms_data do
        {
          startDate: 1.day.from_now.iso8601(3),
          endDate: 1.month.from_now.iso8601(3)
        }
      end
    end

    trait :with_passed_start_date_and_future_end_date do
      lms_data do
        {
          startDate: 1.day.ago.iso8601(3),
          endDate: 1.month.from_now.iso8601(3)
        }
      end
    end
    trait :passed do
      lms_data do
        {
          startDate: 1.month.ago.iso8601(3),
          endDate: 1.day.ago.iso8601(3)
        }
      end
    end

    trait :open_for_registrations do
      lms_data do
        {
          startDate: 1.day.from_now.iso8601(3),
          endDate: 1.month.from_now.iso8601(3)
        }
      end
    end

    trait(:ended) do
      lms_data do
        { endDate: 1.day.ago }
      end
    end
  end
end
