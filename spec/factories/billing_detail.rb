unless FactoryBot.factories.registered?(:billing_detail)
  FactoryBot.define do
    factory :billing_detail do
      association :account
      send_invoice_after_checkout { false }
      company_name { FFaker::Company.bs }
      line_1_address { FFaker::Address.street_address }
      line_2_address { FFaker::Address.street_name }
      city { FFaker::Address.city }
      country { FFaker::Address.country }
      email { FFaker::Internet.email }
      postal_code { FFaker::Address.uk_postcode }
      company_number { '12345678' }
      tax_number { 'TAX123456789' }
      invoice_prefix { 'ECO' }
      current_increment { 0 }
    end
  end
end
