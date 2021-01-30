# frozen_string_literal: true

FactoryBot.define do
  factory :program do
    sequence(:title) { |n| "Formation #{n}" }
    association :author
    association :category
    headline { Faker::Company.bs }
    description { Faker::Company.bs }
    duration_in_hours { (5..50).to_a.sample }

    trait :published do
      published { true }
    end

    trait :with_group do
      group { create(:group, lms_data: {}) }
    end

    trait :with_product do
      after(:create) do |program|
        create(:product, item: program)
      end
    end

    trait :with_future_sessions do
      after(:create) do |program|
        create(
          :session,
          program: program,
          start_date_time: DateTime.now + 2.days,
          end_date_time: DateTime.now + 4.days,
        )
        create(
          :session,
          program: program,
          start_date_time: DateTime.now + 2.days,
          end_date_time: DateTime.now + 4.days,
        )
      end
    end
  end
end
