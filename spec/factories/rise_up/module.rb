FactoryBot.define do
  factory :rise_up_module, class: RiseUp::Module do
    association :account
    association :training, factory: :rise_up_training
    lms_data { { key: 'value' }.to_json }
    lms_name { 'random_lms_name' }
    sequence(:lms_id) { |n| "lms_id-#{n}" }
  end
end
