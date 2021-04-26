FactoryBot.define do
  factory :session do
    association :program
    association :account

    trait :open_for_registrations do
      lms_data do
        {
          'startDate': 1.day.from_now.iso8601(3),
          'endDate': 1.month.from_now.iso8601(3)
        }
      end
    end

    trait(:ended) do
      lms_data do
        { 'endDate': 1.day.ago }
      end
    end
  end
end
