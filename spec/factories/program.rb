# frozen_string_literal: true

FactoryBot.define do
  factory :program do
    sequence(:yunoo_title) { |n| "Formation #{n}" }
    author { create :author, account: account }
    association :account
    session_subscription_mode { 'sliding' }
    headline { Faker::Company.bs }
    description { Faker::Company.bs }
    duration_in_hours { (5..50).to_a.sample }

    trait :published do
      publication_status { 'published' }
    end

    trait :draft do
      publication_status { 'draft' }
    end

    trait :upcoming do
      publication_status { 'upcoming' }
    end

    trait :with_group do |_program|
      group do
        create(:group, lms_data: {})
      end
    end

    trait :sliding do
      session_subscription_mode { 'sliding' }
    end

    trait :unique do
      session_subscription_mode { 'unique' }
    end

    trait :selectable do
      session_subscription_mode { 'selectable' }
    end

    trait :premium_account do
      association :account, :premium
    end

    trait :essential_account do
      association :account, :essential
    end

    trait :basic_account do
      association :account, :basic
    end

    trait :with_product do
      after(:create) do |program|
        create(
          :product,
          item: program,
          account: program.account
        )
      end
    end

    trait :with_author do
      after(:create) do |program|
        create(:author, account: program.account)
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
          program: program,
          skill: skill
        )
      end
    end

    trait :with_future_start_date_sessions do
      after(:create) do |program|
        create(
          :session,
          account: program.account,
          program: program,
          lms_data: {
            startDate: 1.day.from_now.iso8601(3),
            endDate: 1.month.from_now.iso8601(3)
          }
        )
        create(
          :session,
          account: program.account,
          program: program,
          lms_data: {
            startDate: 2.day.from_now.iso8601(3),
            endDate: 2.month.from_now.iso8601(3)
          }
        )
      end
    end
  end
end
