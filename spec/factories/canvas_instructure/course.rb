# spec/factories/canvas_instructure_course.rb
FactoryBot.define do
  factory :canvas_instructure_course, class: 'CanvasInstructure::Course' do
    lms_id { Faker::Alphanumeric.alphanumeric(number: 10) }
    lms_name { Faker::Name.name }
    lms_data { { key: 'value' }.to_json }
    association :account
  end
end
