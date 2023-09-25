# spec/factories/moodle_section.rb
FactoryBot.define do
  factory :moodle_section, class: 'Moodle::Section' do
    lms_id { Faker::Alphanumeric.alphanumeric(number: 10) }
    lms_name { Faker::Name.name }
    lms_data { { key: 'value' }.to_json }
    position { Faker::Number.number(digits: 2) }
    association :account
    association :course, factory: :course
  end
end
