# spec/factories/<%= @lms_name.underscore %>_<%= name.underscore %>.rb
FactoryBot.define do
  factory :<%= @lms_name.underscore %>_<%= name.underscore %>, class: '<%= @lms_name.classify %>::<%= name.classify %>' do
    lms_id { Faker::Alphanumeric.alphanumeric(number: 10) }
    lms_name { Faker::Name.name }
    lms_data { { "key": "value" }.to_json }
    association :account
  end
end
