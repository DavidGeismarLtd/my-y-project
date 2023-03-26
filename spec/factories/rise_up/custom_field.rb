FactoryBot.define do
  factory :rise_up_custom_field, class: RiseUp::CustomField do
    association :account
    name { 'random_name' }
    lms_data { {} }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
