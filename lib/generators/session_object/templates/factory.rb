# spec/factories/<%= @lms_name.underscore %>_<%= name.underscore %>.rb
FactoryBot.define do
  factory :<%= @lms_name.underscore %>_<%= name.underscore %>, class: '<%= @lms_name.classify %>::<%= name.classify %>' do
    association :account
    <%= options[:belongs_to].underscore %> { create(:<%= @lms_name.underscore %>_<%= options[:belongs_to].underscore %>, account: account) }
    lms_id { Faker::Alphanumeric.alphanumeric(number: 10) }
    lms_name { Faker::Name.name }
    lms_data { { "key": "value" }.to_json }
    start_date { 1.day.from_now }
    end_date { 1.month.from_now }
  end
end
