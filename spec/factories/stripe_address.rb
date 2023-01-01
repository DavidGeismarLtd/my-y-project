FactoryBot.define do
  factory :stripe_address, class: OpenStruct do
    city { FFaker::Address.city }
    line1 { FFaker::Address.street_address }
    line2 { FFaker::Address.secondary_address }
    state { FFaker::Address.us_state_abbr }
    country { FFaker::Address.country_code }
    postal_code { FFaker::Address.zip_code }
  end
end
