FactoryBot.define do
  factory :group do
    association :account
    lms_data { '{}' }
  end
end
