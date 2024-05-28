require 'rails_helper'

RSpec.describe StripeWebhooks::EventsController, type: :request, skip: 'Skipping all tests in this file for now' do
  skip 'Skipping all tests in this file for now'

  context 'subscription_deleted' do
    let(:subscription_deleted_event) do
      { 'id' => 'evt_1N7EQ9AR2BXLFdw0yv5Ued3J',
        'data' =>
        {
          'previous_attributes' => {
            'quantity' => 1
          },
          'object' =>
          { 'id' => 'random_stripe_id',
            'canceled_at' => 1_683_968_841,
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
            'items' =>
            { 'url' => '/v1/subscription_items?subscription=sub_1N7EO1AR2BXLFdw036FqmwRd',
              'data' =>
              [{ 'id' => 'si_Nt0OBEmkwnfcx4',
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
                 'object' => 'subscription_item',
                 'created' => 1_683_968_709,
                 'metadata' => {},
                 'quantity' => 1,
                 'tax_rates' => [],
                 'subscription' => 'sub_1N7EO1AR2BXLFdw036FqmwRd',
                 'billing_thresholds' => nil }],
              'object' => 'list',
              'has_more' => false,
              'total_count' => 1 },
            'object' => 'subscription',
            'status' => 'canceled',
            'created' => 1_683_968_709,
            'currency' => 'eur',
            'customer' => 'cus_Nt0OKSdaNyKg9j',
            'discount' => nil,
            'ended_at' => 1_683_968_841,
            'livemode' => false,
            'metadata' =>
            { 'shop_id' => '3',
              'user_id' => '6292',
              'products' => '[{"product_id":"763","learning_item_global_id":"gid://yunoo/ThreeSixtyLearning::Group/12784","stripe_price_id":"price_1N7EDLAR2BXLFdw0lBlw5qHR"}]',
              'account_id' => "#{account.id}",
              'user_locale' => 'fr' },
            'quantity' => 1,
            'schedule' => nil,
            'cancel_at' => nil,
            'trial_end' => nil,
            'start_date' => 1_683_968_709,
            'test_clock' => nil,
            'application' => 'ca_JVygKXnwLWa8rwcCBHIMI6vIcYDBfZCr',
            'canceled_at' => 1_683_968_841,
            'description' => nil,
            'trial_start' => nil,
            'on_behalf_of' => nil,
            'automatic_tax' => { 'enabled' => true },
            'transfer_data' => nil,
            'days_until_due' => nil,
            'default_source' => nil,
            'latest_invoice' => 'in_1N7EO1AR2BXLFdw0yn83pHHM',
            'pending_update' => nil,
            'trial_settings' => { 'end_behavior' => { 'missing_payment_method' => 'create_invoice' } },
            'pause_collection' => nil,
            'payment_settings' => { 'payment_method_types' => nil, 'payment_method_options' => nil,
                                    'save_default_payment_method' => 'off' },
            'collection_method' => 'charge_automatically',
            'default_tax_rates' => [],
            'billing_thresholds' => nil,
            'current_period_end' => 1_686_647_109,
            'billing_cycle_anchor' => 1_683_968_709,
            'cancel_at_period_end' => false,
            'cancellation_details' => { 'reason' => 'cancellation_requested', 'comment' => nil, 'feedback' => nil },
            'current_period_start' => 1_683_968_709,
            'pending_setup_intent' => nil,
            'default_payment_method' => 'pm_1N7EO0AR2BXLFdw0h6BFM6Ge',
            'application_fee_percent' => 10.0,
            'pending_invoice_item_interval' => nil,
            'next_pending_invoice_item_invoice' => nil }
        },
        'type' => 'customer.subscription.deleted',
        'object' => 'event',
        'created' => 1_683_968_841,
        'request' => { 'id' => nil, 'idempotency_key' => 'a5f958f4-cb33-42b0-a03b-e96807ba858c' },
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
      allow(Subscriptions::HandleCancelationJob).to receive(:perform_later).and_return(true)
      allow(Stripe::ConstructEventService).to receive(:call).and_return(OpenStruct.new(subscription_deleted_event))
    end
    it 'renders a 200' do
      post 'http://app.lvh.me:3000/stripe_webhooks/events', params: subscription_deleted_event.to_json, headers: { 'Content-Type' => 'application/json' }
      expect(response).to have_http_status(:success)
    end

    it 'creates a stripe_event' do
      expect do
        post 'http://app.lvh.me:3000/stripe_webhooks/events', params: subscription_deleted_event.to_json, headers: { 'Content-Type' => 'application/json' }
      end.to change { StripeEvent.count }.by(1)
    end

    it 'updates the subscription to status canceled' do
      post 'http://app.lvh.me:3000/stripe_webhooks/events', params: subscription_deleted_event.to_json, headers: { 'Content-Type' => 'application/json' }
      expect(subscription.reload.status).to eq('canceled')
    end

    it 'updates the subscription to status canceled_at' do
      post 'http://app.lvh.me:3000/stripe_webhooks/events', params: subscription_deleted_event.to_json, headers: { 'Content-Type' => 'application/json' }
      expect(subscription.reload.canceled_at).to eq(Time.at(1_683_968_841))
    end

    it 'calls the handle cancelation job' do
      expect(Subscriptions::HandleCancelationJob).to receive(:perform_later).with(subscription.id, anything)
      post 'http://app.lvh.me:3000/stripe_webhooks/events', params: subscription_deleted_event.to_json, headers: { 'Content-Type' => 'application/json' }
    end
  end
end
