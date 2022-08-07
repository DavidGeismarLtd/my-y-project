FactoryBot.define do
  factory :stripe_payment_intent, class: OpenStruct do
    id { 'pi_3LT3rU2HqMLaRN4C0OQZWbE0' }
    amount { 16_739 }
    object { 'payment_intent' }
    review { nil }
    source { nil }
    status { 'succeeded' }
    charges do
      { 'url' => '/v1/charges?payment_intent=pi_3LT3rU2HqMLaRN4C0OQZWbE0',
        'data' =>
      [{ 'id' => 'ch_3LT3rU2HqMLaRN4C0vTI30rU',
         'paid' => true,
         'order' => nil,
         'amount' => 16_739,
         'object' => 'charge',
         'review' => nil,
         'source' => nil,
         'status' => 'succeeded',
         'created' => 1_659_619_076,
         'dispute' => nil,
         'invoice' => nil,
         'outcome' => { 'type' => 'authorized', 'reason' => nil, 'risk_level' => 'normal',
                        'network_status' => 'approved_by_network', 'seller_message' => 'Payment complete.' },
         'refunds' => { 'url' => '/v1/charges/ch_3LT3rU2HqMLaRN4C0vTI30rU/refunds', 'data' => [], 'object' => 'list',
                        'has_more' => false, 'total_count' => 0 },
         'captured' => true,
         'currency' => 'eur',
         'customer' => 'cus_LksmMyA3calNYn',
         'disputed' => false,
         'livemode' => true,
         'metadata' => {},
         'refunded' => false,
         'shipping' => nil,
         'application' => 'ca_IwMJdZf8DiSzgSDqYnbb4eNvPQpKglKL',
         'description' => nil,
         'destination' => nil,
         'receipt_url' => 'https://pay.stripe.com/receipts/payment/CAcQARoXChVhY2N0XzFKdFVkWDJIcU1MYVJONEMoiY6vlwYyBhV3Z6IXYTosFhjR6PRefnaJgfQfgHYzHjCWt-3V7keh9OsOWv7yR_j-DV5EELZI77UemRg',
         'failure_code' => nil,
         'on_behalf_of' => nil,
         'fraud_details' => {},
         'receipt_email' => nil,
         'transfer_data' => nil,
         'payment_intent' => 'pi_3LT3rU2HqMLaRN4C0OQZWbE0',
         'payment_method' => 'pm_1LT3vy2HqMLaRN4CRMR1eYYC',
         'receipt_number' => nil,
         'transfer_group' => nil,
         'amount_captured' => 16_739,
         'amount_refunded' => 0,
         'application_fee' => 'fee_1LT3w22HqMLaRN4CwjZfnHSC',
         'billing_details' =>
         { 'name' => 'Luca Vasirani', 'email' => 'l.dambrosio@hostinato.it', 'phone' => nil,
           'address' => { 'city' => 'Castellanza', 'line1' => 'Via Cavour 5', 'line2' => nil, 'state' => 'VA', 'country' => 'IT', 'postal_code' => '21053' } },
         'failure_message' => nil,
         'source_transfer' => nil,
         'balance_transaction' => 'txn_3LT3rU2HqMLaRN4C0iYvgatN',
         'statement_descriptor' => nil,
         'application_fee_amount' => 2470,
         'payment_method_details' =>
         { 'card' =>
           { 'brand' => 'mastercard',
             'last4' => '8626',
             'checks' => { 'cvc_check' => 'pass', 'address_line1_check' => 'unavailable',
                           'address_postal_code_check' => 'unavailable' },
             'wallet' => nil,
             'country' => 'IT',
             'funding' => 'credit',
             'mandate' => nil,
             'network' => 'mastercard',
             'exp_year' => 2024,
             'exp_month' => 2,
             'fingerprint' => 'HhM6XB7OVEe80wrj',
             'installments' => nil,
             'three_d_secure' => nil },
           'type' => 'card' },
         'failure_balance_transaction' => nil,
         'statement_descriptor_suffix' => nil,
         'calculated_statement_descriptor' => 'PRESTASHOP SA' }],
        'object' => 'list',
        'has_more' => false,
        'total_count' => 1 }
    end
    created { 1_659_618_796 }
    invoice { nil }
    currency { 'eur' }
    customer { 'cus_LksmMyA3calNYn' }
    livemode { true }
    metadata { {} }
    shipping { nil }
    processing { nil }
    application { 'ca_IwMJdZf8DiSzgSDqYnbb4eNvPQpKglKL' }
    canceled_at { nil }
    description { nil }
    next_action { nil }
    on_behalf_of { nil }
    client_secret { 'pi_3LT3rU2HqMLaRN4C0OQZWbE0_secret_W1U6cBKFclHPWvFk4q3CnrfJl' }
    receipt_email { nil }
    transfer_data { nil }
    amount_details { { 'tip' => {} } }
    capture_method { 'automatic' }
    payment_method { 'pm_1LT3vy2HqMLaRN4CRMR1eYYC' }
    transfer_group { nil }
    amount_received { 16_739 }
    amount_capturable { 0 }
    last_payment_error { nil }
    setup_future_usage { nil }
    cancellation_reason { nil }
    confirmation_method { 'automatic' }
    payment_method_types { %w[card sepa_debit] }
    statement_descriptor { nil }
    application_fee_amount { 2470 }
    payment_method_options do
      {
        'card' => {
          'network' => nil,
          'installments' => nil,
          'mandate_options' => nil,
          'request_three_d_secure' => 'automatic'
        },
        'sepa_debit' => {}
      }
    end
    automatic_payment_methods { nil }
    statement_descriptor_suffix { nil }
  end
end
