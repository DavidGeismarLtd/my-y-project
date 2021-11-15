FactoryBot.define do
  factory :billing_detail do
    association :account
    send_invoice_after_checkout { false }
    company_name { Faker::Company.bs }
    line_1_address { Faker::Address.street_address }
    line_2_address { Faker::Address.community }
    city { Faker::Address.city }
    country { Faker::Address.country }
    email { Faker::Internet.email }
    postal_code { Faker::Address.postcode }
    company_number { '12345678' }
    tax_number { 'TAX123456789' }
    invoice_prefix { 'ECO' }
    current_increment { 0 }
  end
end
