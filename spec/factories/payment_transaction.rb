FactoryBot.define do
  factory :payment_transaction do
    association :user
    association :shop
    association :account
    association :stripe_event
    total_with_tax { 100_000 }
    total_without_tax { 80_000 }
    total_discount { 10_000 }
    total_tax { 10_000 }
    stripe_checkout_session do
      {
        'id' => 'cs_test_b184aAzTZz9Bqx4NuTkKDX2t1wVLO0cFZJSGIlHHRfVfjrwO38FHtMJPz8',
        'url' => nil, 'mode' => 'payment', 'locale' => 'en', 'object' => 'checkout.session',
        'status' => 'complete', 'consent' => nil, 'currency' => 'eur', 'customer' => 'cus_LMYusB11N3mZS5',
        'livemode' => false,
        'metadata' => {
          'shop_id' => '3',
          'user_id' => '975',
          'account_id' => '28',
          'products' => '[]',
          'session_ids' => '10248',
          'group_ids' => '',
          'user_locale' => 'en'
        },
        'shipping' => nil,
        'cancel_url' => 'https://demo.yunoo.io/en/programs/69',
        'expires_at' => 1_647_972_983,
        'submit_type' => 'pay',
        'success_url' => 'https://demo.yunoo.io/en/thank-you?checkout_session_id={CHECKOUT_SESSION_ID}',
        'amount_total' => 19_900,
        'payment_link' => nil,
        'setup_intent' => nil,
        'subscription' => nil,
        'automatic_tax' => { 'status' => nil, 'enabled' => false },
        'shipping_rate' => nil,
        'total_details' => { 'amount_tax' => 0, 'amount_discount' => 0, 'amount_shipping' => 0 },
        'customer_email' => nil,
        'payment_intent' => 'pi_3KfpmF2HceVT1qkM12a03EaH',
        'payment_status' => 'paid',
        'recovered_from' => nil,
        'amount_subtotal' => 19_900,
        'after_expiration' => nil,
        'customer_details' => {
          'email' => 'dageismar+testus@gmail.com',
          'phone' => nil,
          'tax_ids' => [],
          'tax_exempt' => 'none'
        },
        'shipping_options' => [],
        'customer_creation' => nil,
        'tax_id_collection' => { 'enabled' => true },
        'consent_collection' => nil,
        'client_reference_id' => nil,
        'payment_method_types' => ['card'],
        'allow_promotion_codes' => true,
        'payment_method_options' => {},
        'phone_number_collection' => { 'enabled' => false },
        'billing_address_collection' => 'required',
        'shipping_address_collection' => nil
      }
    end
  end
end
