# spec/factories/moodle_module.rb
FactoryBot.define do
  factory :moodle_module, class: 'Moodle::Module' do
    lms_id { Faker::Alphanumeric.alphanumeric(number: 10) }
    lms_name { Faker::Name.name }
    lms_data { { key: 'value' }.to_json }
    position { Faker::Number.number(digits: 2) }
    association :account
    association :section, factory: :section
  end
end
