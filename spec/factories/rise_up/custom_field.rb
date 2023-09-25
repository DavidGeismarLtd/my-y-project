FactoryBot.define do
  factory :rise_up_custom_field, class: RiseUp::CustomField do
    association :account
    name { 'random_name' }
    lms_name { 'random_lms_name' }
    lms_data { { key: 'value' }.to_json }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
