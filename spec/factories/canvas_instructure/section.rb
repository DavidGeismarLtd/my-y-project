# spec/factories/canvas_instructure_section.rb
FactoryBot.define do
  factory :canvas_instructure_section, class: 'CanvasInstructure::Section' do
    association :account
    course { create(:canvas_instructure_course, account:) }
    lms_id { Faker::Alphanumeric.alphanumeric(number: 10) }
    lms_name { Faker::Name.name }
    lms_data { { key: 'value' }.to_json }
    start_date { 1.day.from_now }
    end_date { 1.month.from_now }
  end
end
