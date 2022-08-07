FactoryBot.define do
  factory :stripe_customer, class: OpenStruct do
    id { 'cus_LksmMyA3calNYn' }
    name { 'Hostinato S.R.L.' }
    email { 'l.dambrosio@hostinato.it' }
    phone { nil }
    object { 'customer' }
    address { build(:stripe_address) }
    balance { 0 }
    created { 1_653_495_896 }
    currency { nil }
    discount { nil }
    livemode { true }
    metadata { {} }
    shipping { nil }
    delinquent { false }
    tax_exempt { 'none' }
    test_clock { nil }
    description { nil }
    default_source { nil }
    invoice_prefix { '362085AD' }
    default_currency { nil }
    invoice_settings do
      { 'footer' => nil, 'custom_fields' => nil, 'rendering_options' => nil,
        'default_payment_method' => nil }
    end
    preferred_locales { [] }
  end
end
