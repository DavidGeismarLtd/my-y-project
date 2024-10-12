FactoryBot.define do
  factory :paystack_event do
    association :account
    data { {} }
    sequence(:paystack_event_id) { |n| "evt_1KTGiSKKjaxwtHS6k7yxG#{n}" }
  end
  trait :charge_succeeded do
    { 'id' => 4_267_268_117,
      'domain' => 'test',
      'status' => 'success',
      'reference' => 'T450742928330768',
      'amount' => 15_000,
      'message' => nil,
      'gateway_response' => 'Successful',
      'paid_at' => '2024-10-12T10:31:32.000Z',
      'created_at' => '2024-10-12T10:30:46.000Z',
      'channel' => 'card',
      'currency' => 'ZAR',
      'ip_address' => '143.58.159.84',
      'metadata' => { 'referrer' => 'https://paystack.com/pay/24b812ccba6ce56e6d9f' },
      'fees_breakdown' => nil,
      'log' => nil,
      'fees' => 616,
      'fees_split' => nil,
      'authorization' =>
     { 'authorization_code' => 'AUTH_l1x63yolm9',
       'bin' => '408408',
       'last4' => '4081',
       'exp_month' => '12',
       'exp_year' => '2030',
       'channel' => 'card',
       'card_type' => 'visa ',
       'bank' => 'TEST BANK',
       'country_code' => 'ZA',
       'brand' => 'visa',
       'reusable' => true,
       'signature' => 'SIG_oah456DVEFfoFWY6r4gO',
       'account_name' => nil,
       'receiver_bank_account_number' => nil,
       'receiver_bank' => nil },
      'customer' => { 'id' => 196_635_650, 'first_name' => 'DI', 'last_name' => 'DO', 'email' => 'di@gamil.com',
                      'customer_code' => 'CUS_fh60wes3h72q9r9', 'phone' => '928383838', 'metadata' => nil, 'risk_action' => 'default', 'international_format_phone' => '+928383838' },
      'plan' => {},
      'subaccount' => {},
      'split' => {},
      'order_id' => nil,
      'paidAt' => '2024-10-12T10:31:32.000Z',
      'requested_amount' => 15_000,
      'pos_transaction_data' => nil,
      'source' => { 'type' => 'web', 'source' => 'checkout', 'entry_point' => 'request_inline', 'identifier' => nil } }
  end
end
