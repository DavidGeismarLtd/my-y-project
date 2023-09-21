# spec/factories/<%= @lms_name.underscore %>_<%= name.underscore %>.rb
FactoryBot.define do
  factory :<%= @lms_name.underscore %>_<%= name.underscore %>, class: '<%= @lms_name.classify %>::<%= name.classify %>' do
    lms_id { Faker::Alphanumeric.alphanumeric(number: 10) }
    lms_name { Faker::Name.name }
    lms_data { { "key": "value" }.to_json }
    position { Faker::Number.number(digits: 2) }
    association :account
    association :<%= options[:belongs_to].underscore %>, factory: :<%= options[:belongs_to].underscore %>
  end
end
