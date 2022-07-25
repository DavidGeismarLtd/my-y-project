FactoryBot.define do
  factory :group do
    association :account
    lms_data { '{}' }
    lms_id { '5f760c123b0aa8974e155335' }
  end
end
