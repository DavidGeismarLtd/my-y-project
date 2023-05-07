FactoryBot.define do
  factory :stripe_checkout_session, class: OpenStruct do
    id { 'cs_live_b1IUjVCgWxPENfpyPyD012lSYskvwNW6UlcrIR6s6tsb203iiROzH84iRN' }
    url { nil }
    mode { 'payment' }
    locale { 'en' }
    object { 'checkout.session' }
    status { 'complete' }
    consent { nil }
    currency { 'eur' }
    customer { build(:stripe_customer).to_h.as_json }
    livemode { true }
    metadata { build(:stripe_metadata).to_h.as_json }
    shipping { nil }
    cancel_url { 'https://catalog.prestashop-academy.com/en/cart' }
    expires_at { 1_659_705_196 }
    line_items { build(:stripe_line_items).to_h.as_json }
    submit_type { 'pay' }
    success_url { 'https://catalog.prestashop-academy.com/en/thank-you?checkout_session_id={CHECKOUT_SESSION_ID}' }
    amount_total { 16_739 }
    payment_link { nil }
    setup_intent { nil }
    subscription { nil }
    automatic_tax { { 'status' => 'complete', 'enabled' => true } }
    shipping_rate { nil }
    total_details { { 'amount_tax' => 0, 'amount_discount' => 0, 'amount_shipping' => 0 } }
    customer_email { nil }
    payment_intent { build(:stripe_payment_intent).to_h.as_json }
    payment_status { 'paid' }
    recovered_from { nil }
    amount_subtotal { 26_000 }
    after_expiration { nil }
    customer_details { build(:stripe_customer_details).to_h.as_json }
    shipping_options { [] }
    customer_creation { nil }
    tax_id_collection { { 'enabled' => true } }
    consent_collection { nil }
    client_reference_id { nil }
    allow_promotion_codes { true }
    payment_method_options { {} }
    phone_number_collection { { 'enabled' => false } }
    billing_address_collection { 'required' }
    shipping_address_collection { nil }
    stripe_payment_intent do
      build(:stripe_payment_intent)
    end
    trait :with_subscription do
      subscription { 1.hour.from_now }
    end
    trait :with_discount do
      total_details { { 'amount_tax' => 0, 'amount_discount' => 100, 'amount_shipping' => 0 } }
    end
  end
end
