FactoryBot.define do
  factory :stripe_customer_details, class: OpenStruct do
    name { 'Hostinato S.R.L.' }
    email { 'l.dambrosio@hostinato.it' }
    phone { nil }
    address { build(:stripe_address).to_h.as_json }
    tax_ids { [{ 'type' => 'eu_vat', 'value' => 'IT08807000966' }] }
    tax_exempt { 'reverse' }
  end
end
