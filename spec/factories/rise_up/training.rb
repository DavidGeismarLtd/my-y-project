# frozen_string_literal: true

FactoryBot.define do
  factory :rise_up_training, class: RiseUp::Training do
    transient do
      account nil
    end
    sequence(:lms_id) { |n| "lms_id-#{n}" }
    lms_name { 'Super cool LMS title' }
    lms_data { { key: 'value' }.to_json }

    trait :with_product do
      after(:create) do |program|
        create(
          :product,
          learning_item: program,
          account: program.account
        )
      end
    end

    trait :with_lms_data do
      lms_data do
        {
          _id: '5f88a3f579baad0d43886342'
        }
      end
    end

    trait :with_skills do
      after(:create) do |program|
        skill = create(
          :skill,
          account: program.account
        )
        create(
          :programs_skill,
          account: program.account,
          program:,
          skill:
        )
      end
    end

    trait :with_future_start_date_session_groups do
      after(:create) do |training|
        create(
          :rise_up_session_group,
          account: training.account,
          lms_name: 'Session group 1',
          training:,
          lms_data: {
            startDate: 1.day.from_now.iso8601(3),
            endDate: 1.month.from_now.iso8601(3)
          }
        )
        create(
          :rise_up_session_group,
          lms_name: 'Session group 2',
          account: training.account,
          training:,
          lms_data: {
            startDate: 2.day.from_now.iso8601(3),
            endDate: 2.month.from_now.iso8601(3)
          }
        )
      end
    end

    trait :with_future_start_date_sessions do
      after(:create) do |program|
        create(
          :three_sixty_learning_session,
          account: program.account,
          program:,
          lms_data: {
            startDate: 1.day.from_now.iso8601(3),
            endDate: 1.month.from_now.iso8601(3)
          }
        )
        create(
          :three_sixty_learning_session,
          account: program.account,
          program:,
          lms_data: {
            startDate: 2.day.from_now.iso8601(3),
            endDate: 2.month.from_now.iso8601(3)
          }
        )
      end
    end
  end
end
