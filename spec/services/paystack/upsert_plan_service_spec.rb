# spec/services/paystack/upsert_plan_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::UpsertPlanService do
  let(:product) do
    instance_double(
      'Product',
      id: 1,
      account:,
      paystack_test_plan_id: nil,
      paystack_product_name: 'Test Product',
      paystack_product_description: 'Test Product Description',
      default_price_without_tax_cents: 10_000,
      price_recurring_interval: 'month'
    )
  end
  let(:account) { instance_double('Account', default_currency_code: 'USD') }
  let(:paystack_client) { instance_double('Paystack::ClientService') }
  let(:paystack_plan) { instance_double('PaystackPlan', id: 'plan_123') }

  subject(:service_call) { described_class.call(product:) }

  before do
    allow(::Paystack::ClientService).to receive(:call).with(account, 'test').and_return(paystack_client)
    allow(paystack_client).to receive(:create_plan).and_return(paystack_plan)
    allow(paystack_client).to receive(:update_plan)
    allow(product).to receive(:update_column)
  end

  describe '#call' do
    context 'when the product has no Paystack plan ID for the mode' do
      it 'creates a new Paystack plan and updates the product with the plan ID' do
        service_call
        expect(paystack_client).to have_received(:create_plan).with(
          hash_including(name: 'Test Product', amount: 10_000, currency: 'USD', interval: 'monthly')
        )
        expect(product).to have_received(:update_column).with('paystack_test_plan_id', 'plan_123')
      end
    end

    context 'when the product already has a Paystack plan ID for the mode' do
      before do
        allow(product).to receive(:paystack_test_plan_id).and_return('existing_plan_456')
      end

      it 'updates the existing Paystack plan' do
        service_call
        expect(paystack_client).to have_received(:update_plan).with(
          'existing_plan_456',
          hash_including(name: 'Test Product', amount: 10_000, currency: 'USD', interval: 'monthly')
        )
        expect(product).not_to have_received(:update_column)
      end
    end
  end

  describe 'paystack_plan_params' do
    it 'builds the correct Paystack plan parameters' do
      service = described_class.new(product:)
      expected_params = {
        name: 'Test Product',
        description: 'Test Product Description',
        amount: 10_000,
        currency: 'USD',
        interval: 'monthly',
        send_invoices: false
      }

      expect(service.send(:paystack_plan_params)).to eq(expected_params)
    end
  end
end
