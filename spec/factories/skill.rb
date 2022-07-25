FactoryBot.define do
  factory :skill do
    association :account
    lms_data { {} }
    lms_id { '5f760c123b0aa8974e155335' }
    yunoo_name { 'skill_test' }
  end
end
