FactoryBot.define do
  factory :rise_up_group, class: RiseUp::Group do
    association :account
    lms_data { '{}' }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
