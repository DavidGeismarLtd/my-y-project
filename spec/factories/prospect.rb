FactoryBot.define do
  factory :prospect do
    third_name { 'Pierre Prospect' }
    third_type { 'person' }
    third_email { 'pierre@prospect.com' }
    contact_name { 'Pierre' }
    contact_forename { 'Prospect' }
    contact_email { 'pierre@prospect.com' }
    sellsy_prospect_id { '28473047' }
  end
end
