# spec/factories/moodle_group.rb
FactoryBot.define do
  factory :moodle_group, class: 'Moodle::Group' do
    lms_id { Faker::Alphanumeric.alphanumeric(number: 10) }
    lms_name { Faker::Name.name }
    lms_data { { key: 'value' }.to_json }
    association :account
  end
end
