require 'rails_helper'

RSpec.describe StripeWebhooks::EventsController, type: :request do
  context 'invoice.paid' do
    let(:invoice_paid_event) do
      { 'id' => 'evt_1N7FuxAR2BXLFdw0XNHYbM4c',
        'data' =>
        { 'object' =>
          { 'id' => 'in_1N7FutAR2BXLFdw0jklNwWFk',
            'tax' => 0,
            'paid' => true,
            'lines' =>
            { 'url' => '/v1/invoices/in_1N7FutAR2BXLFdw0jklNwWFk/lines',
              'data' =>
              [{ 'id' => 'il_1N7FutAR2BXLFdw0G3hpekFc',
                 'plan' =>
                  { 'id' => 'price_1N7EDLAR2BXLFdw0lBlw5qHR',
                    'active' => true,
                    'amount' => 2000,
                    'object' => 'plan',
                    'created' => 1_683_968_047,
                    'product' => 'prod_Nt0DZYl9HpISdD',
                    'currency' => 'eur',
                    'interval' => 'month',
                    'livemode' => false,
                    'metadata' => {},
                    'nickname' => nil,
                    'tiers_mode' => nil,
                    'usage_type' => 'licensed',
                    'amount_decimal' => '2000',
                    'billing_scheme' => 'per_unit',
                    'interval_count' => 1,
                    'aggregate_usage' => nil,
                    'transform_usage' => nil,
                    'trial_period_days' => nil },
                 'type' => 'subscription',
                 'price' =>
                  { 'id' => 'price_1N7EDLAR2BXLFdw0lBlw5qHR',
                    'type' => 'recurring',
                    'active' => true,
                    'object' => 'price',
                    'created' => 1_683_968_047,
                    'product' => 'prod_Nt0DZYl9HpISdD',
                    'currency' => 'eur',
                    'livemode' => false,
                    'metadata' => {},
                    'nickname' => nil,
                    'recurring' => { 'interval' => 'month', 'usage_type' => 'licensed', 'interval_count' => 1,
                                     'aggregate_usage' => nil, 'trial_period_days' => nil },
                    'lookup_key' => nil,
                    'tiers_mode' => nil,
                    'unit_amount' => 2000,
                    'tax_behavior' => 'exclusive',
                    'billing_scheme' => 'per_unit',
                    'custom_unit_amount' => nil,
                    'transform_quantity' => nil,
                    'unit_amount_decimal' => '2000' },
                 'amount' => 2000,
                 'object' => 'line_item',
                 'period' => { 'end' => 1_686_652_991, 'start' => 1_683_974_591 },
                 'currency' => 'eur',
                 'livemode' => false,
                 'metadata' =>
                  { 'shop_id' => '3',
                    'user_id' => '6292',
                    'products' => '[{"product_id":"763","learning_item_global_id":"gid://yunoo/ThreeSixtyLearning::Group/12784","stripe_price_id":"price_1N7EDLAR2BXLFdw0lBlw5qHR"}]',
                    'account_id' => "#{account.id}",
                    'user_locale' => 'fr' },
                 'quantity' => 1,
                 'discounts' => [],
                 'proration' => false,
                 'tax_rates' => [],
                 'description' => '1 × Test abonnement (at €20.00 / month)',
                 'tax_amounts' => [{ 'amount' => 0, 'tax_rate' => 'txr_1N69EKAR2BXLFdw0IUdoOId7', 'inclusive' => false,
                                     'taxable_amount' => 0, 'taxability_reason' => 'not_collecting' }],
                 'discountable' => true,
                 'subscription' => 'sub_1N7FutAR2BXLFdw0spbyWZWt',
                 'discount_amounts' => [],
                 'proration_details' => { 'credited_items' => nil },
                 'subscription_item' => 'si_Nt1yhxyQbIfixq',
                 'amount_excluding_tax' => 2000,
                 'unit_amount_excluding_tax' => '2000' }],
              'object' => 'list',
              'has_more' => false,
              'total_count' => 1 },
            'quote' => nil,
            'total' => 2000,
            'charge' => 'ch_3N7FuuAR2BXLFdw01BB0thfT',
            'footer' => nil,
            'number' => '0F694237-0123',
            'object' => 'invoice',
            'status' => 'paid',
            'created' => 1_683_974_591,
            'currency' => 'eur',
            'customer' => 'cus_Nt1ydSA8hp4EQX',
            'discount' => nil,
            'due_date' => nil,
            'livemode' => false,
            metadata: { 'shop_id' => '3', 'user_id' => '6292', account_id: "#{account.id}", 'user_locale' => 'fr' },
            'subtotal' => 2000,
            'attempted' => true,
            'discounts' => [],
            'amount_due' => 2000,
            'period_end' => 1_683_974_591,
            'test_clock' => nil,
            'amount_paid' => 2000,
            'application' => 'ca_JVygKXnwLWa8rwcCBHIMI6vIcYDBfZCr',
            'description' => nil,
            'invoice_pdf' => 'https://pay.stripe.com/invoice/acct_1Lc8s1AR2BXLFdw0/test_YWNjdF8xTGM4czFBUjJCWExGZHcwLF9OdDF5aUFmd0U4bk12Y0RXRnpwZzU2VDl2UWFRSjFsLDc0NTE1Mzk10200rVdHyMr3/pdf?s=ap',
            'account_name' => 'DEMO CL LIV STAG',
            'auto_advance' => false,
            'from_invoice' => nil,
            'on_behalf_of' => nil,
            'period_start' => 1_683_974_591,
            'subscription' => 'sub_1N7FutAR2BXLFdw0spbyWZWt',
            'attempt_count' => 1,
            'automatic_tax' => { 'status' => 'complete', 'enabled' => true },
            'custom_fields' => nil,
            'customer_name' => 'David GEISMAR',
            'shipping_cost' => nil,
            'transfer_data' => nil,
            'billing_reason' => 'subscription_create',
            'customer_email' => 'davidgeismar+zeurbbba@yunoo.io',
            'customer_phone' => nil,
            'default_source' => nil,
            'ending_balance' => 0,
            'payment_intent' => 'pi_3N7FuuAR2BXLFdw01UspqJ6L',
            'receipt_number' => nil,
            'account_country' => 'GB',
            'account_tax_ids' => nil,
            'amount_shipping' => 0,
            'latest_revision' => nil,
            'amount_remaining' => 0,
            'customer_address' => { 'city' => 'London', 'line1' => '73 Brunswick House', 'line2' => '73', 'state' => nil,
                                    'country' => 'FR', 'postal_code' => 'W69LH' },
            'customer_tax_ids' => [],
            'paid_out_of_band' => false,
            'payment_settings' => { 'default_mandate' => nil, 'payment_method_types' => nil,
                                    'payment_method_options' => nil },
            'shipping_details' => nil,
            'starting_balance' => 0,
            'collection_method' => 'charge_automatically',
            'customer_shipping' => nil,
            'default_tax_rates' => [],
            'rendering_options' => nil,
            'total_tax_amounts' => [{ 'amount' => 0, 'tax_rate' => 'txr_1N69EKAR2BXLFdw0IUdoOId7', 'inclusive' => false,
                                      'taxable_amount' => 0, 'taxability_reason' => 'not_collecting' }],
            'hosted_invoice_url' => 'https://invoice.stripe.com/i/acct_1Lc8s1AR2BXLFdw0/test_YWNjdF8xTGM4czFBUjJCWExGZHcwLF9OdDF5aUFmd0U4bk12Y0RXRnpwZzU2VDl2UWFRSjFsLDc0NTE1Mzk10200rVdHyMr3?s=ap',
            'status_transitions' => { 'paid_at' => 1_683_974_593, 'voided_at' => nil, 'finalized_at' => 1_683_974_591,
                                      'marked_uncollectible_at' => nil },
            'customer_tax_exempt' => 'none',
            'total_excluding_tax' => 2000,
            'next_payment_attempt' => nil,
            'statement_descriptor' => nil,
            'webhooks_delivered_at' => nil,
            'application_fee_amount' => 200,
            'default_payment_method' => nil,
            'subtotal_excluding_tax' => 2000,
            'total_discount_amounts' => [],
            'last_finalization_error' => nil,
            'pre_payment_credit_notes_amount' => 0,
            'post_payment_credit_notes_amount' => 0 } },
        'type' => 'invoice.paid',
        'object' => 'event',
        'created' => 1_683_974_594,
        'request' => { 'id' => 'req_ZRmKQreU4k81m0', 'idempotency_key' => '157d8871-de43-4d98-b425-879d47c3afca' },
        'livemode' => false,
        'api_version' => '2022-08-01',
        'pending_webhooks' => 2 }
    end

    let!(:account) do
      create(
        :account,
        :with_global_config,
        :with_default_currency_eur, :with_default_language_fr,
        subdomain: 'app'
      )
    end

    let!(:subscription) do
      create(:subscription, account:, stripe_id: 'random_stripe_id')
    end

    before do
      allow(Stripe::ConstructEventService).to receive(:call).and_return(OpenStruct.new(invoice_paid_event))
    end
    it 'renders a 200' do
      post 'http://app.lvh.me:3000/stripe_webhooks/events', params: invoice_paid_event.to_json, headers: { 'Content-Type' => 'application/json' }
      expect(response).to have_http_status(:success)
    end

    it 'creates a stripe_event' do
      expect do
        post 'http://app.lvh.me:3000/stripe_webhooks/events', params: invoice_paid_event.to_json, headers: { 'Content-Type' => 'application/json' }
      end.to change { StripeEvent.count }.by(1)
    end

    it 'updates the subscription to status active' do
      post 'http://app.lvh.me:3000/stripe_webhooks/events', params: invoice_paid_event.to_json, headers: { 'Content-Type' => 'application/json' }
      expect(subscription.reload.status).to eq('active')
    end
  end
end
