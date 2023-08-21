require 'rails_helper'

RSpec.describe StripeWebhooks::EventsController, type: :request do
  context 'subscription_updated' do
    let(:subscription_updated_event) do
      { 'id' => 'evt_1N7EO5AR2BXLFdw0NromnBG3',
        'data' =>
        { 'object' =>
          { 'id' => 'random_stripe_id',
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
            'status' => 'active',
            'created' => 1_683_968_709,
            'currency' => 'eur',
            'customer' => 'cus_Nt0OKSdaNyKg9j',
            'discount' => nil,
            'ended_at' => nil,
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
            'canceled_at' => nil,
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
            'cancellation_details' => { 'reason' => nil, 'comment' => nil, 'feedback' => nil },
            'current_period_start' => 1_683_968_709,
            'pending_setup_intent' => nil,
            'default_payment_method' => 'pm_1N7EO0AR2BXLFdw0h6BFM6Ge',
            'application_fee_percent' => 10.0,
            'pending_invoice_item_interval' => nil,
            'next_pending_invoice_item_invoice' => nil },
          'previous_attributes' => { 'status' => 'incomplete', 'default_payment_method' => nil, 'quantity' => 2 } },
        'type' => 'customer.subscription.updated',
        'object' => 'event',
        'created' => 1_683_968_711,
        'request' => { 'id' => 'req_mKB51l9BolBL3j', 'idempotency_key' => '9e37e4b2-84c0-4286-bb95-95915758de70' },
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
      allow(Stripe::ConstructEventService).to receive(:call).and_return(OpenStruct.new(subscription_updated_event))
      allow(Organizations::UpdateSubscriptionQuantityService).to receive(:call).and_return(true)
    end
    it 'renders a 200' do
      post 'http://app.lvh.me:3000/stripe_webhooks/events', params: subscription_updated_event.to_json, headers: { 'Content-Type' => 'application/json' }
      expect(response).to have_http_status(:success)
    end

    it 'creates a stripe_event' do
      expect do
        post 'http://app.lvh.me:3000/stripe_webhooks/events', params: subscription_updated_event.to_json, headers: { 'Content-Type' => 'application/json' }
      end.to change { StripeEvent.count }.by(1)
    end

    it 'associates the stripe event to the subscription' do
      post 'http://app.lvh.me:3000/stripe_webhooks/events', params: subscription_updated_event.to_json, headers: { 'Content-Type' => 'application/json' }
      expect(StripeEvent.last.reload.subscription).to eq(subscription)
    end

    it 'updates the subscription to status incomplete' do
      post 'http://app.lvh.me:3000/stripe_webhooks/events', params: subscription_updated_event.to_json, headers: { 'Content-Type' => 'application/json' }
      expect(subscription.reload.status).to eq('active')
    end
  end
end
