# frozen_string_literal: true

FactoryBot.define do
  factory :program do
    sequence(:title) { |n| "Formation #{n}" }
    association :author
    association :account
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

    trait :with_group do
      group { create(:group, lms_data: {}) }
    end

    trait :dpc do
      association :category, :dpc
    end

    trait :university do
      association :category, :university
    end

    trait :masterclass do
      association :category, :masterclass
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
        create(:product, item: program, account: program.account)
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

    trait :with_future_start_date_sessions do
      after(:create) do |program|
        create(
          :session,
          account: program.account,
          program: program,
          lms_data: {
            startDate: '2021-12-31T16:08:37.470Z',
            endDate: '2022-02-19T16:08:37.470Z'
          }
        )
        create(
          :session,
          account: program.account,
          program: program,
          lms_data: {
            startDate: '2021-02-03T16:08:37.470Z',
            endDate: '2021-03-31T16:08:37.470Z'
          }
        )
      end
    end
  end
end
