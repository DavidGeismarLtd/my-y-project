FactoryBot.define do
  factory :rise_up_group, class: RiseUp::Group do
    association :account
    lms_data { { key: 'value' }.to_json }
    lms_name { 'random_lms_name' }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
