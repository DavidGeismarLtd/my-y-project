FactoryBot.define do
  factory :stripe_address, class: OpenStruct do
    city { 'Castellanza' }
    line1 { 'Via Cavour 5' }
    line2 { nil }
    state { 'VA' }
    country { 'IT' }
    postal_code { '21053' }
  end
end
