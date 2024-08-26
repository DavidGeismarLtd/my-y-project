# spec/factories/canvas_instructure_module.rb
FactoryBot.define do
  factory :canvas_instructure_module, class: 'CanvasInstructure::Module' do
    lms_id { Faker::Alphanumeric.alphanumeric(number: 10) }
    lms_name { Faker::Name.name }
    lms_data { { key: 'value' }.to_json }
    position { Faker::Number.number(digits: 2) }
    association :account
    association :course, factory: :course
  end
end
