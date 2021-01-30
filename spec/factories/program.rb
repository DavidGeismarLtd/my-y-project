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
          lms_data: {
            startDate: '2021-12-31T16:08:37.470Z'
          }
        )
        create(
          :session,
          program: program,
          lms_data: {
            startDate: '2021-02-03T16:08:37.470Z'
          }
        )
      end
    end
  end
end
