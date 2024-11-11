# spec/services/paystack/transactions/initialize_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::Transactions::InitializeService do
  let(:account) { instance_double('Account', app_host: 'example.com', id: 1) }
  let(:user) { instance_double('User', id: 42, email: 'user@example.com') }
  let(:cart) { [{ product_id: 1, quantity: 2 }, { product_id: 2, quantity: 1 }] }
  let(:payment_mode) { 'test' }
  let(:currency) { 'USD' }
  let(:paystack_client) { instance_double('Paystack::ClientService') }
  let(:transaction) { instance_double('PaystackTransaction', authorization_url: 'https://paystack.com/auth_url') }
  let(:product1) do
    instance_double('Product', id: 1, paystack_test_plan_id: 'plan_123', acquisition_mode: 'purchase',
                               default_price_without_tax_cents: 1000)
  end
  let(:product2) do
    instance_double('Product', id: 2, paystack_test_plan_id: nil, acquisition_mode: 'purchase',
                               default_price_without_tax_cents: 2000)
  end

  subject(:service_call) do
    described_class.call(
      account:,
      user:,
      cart:,
      payment_mode:,
      currency:
    )
  end

  before do
    allow(::Paystack::ClientService).to receive(:call).with(account, payment_mode).and_return(paystack_client)
    allow(paystack_client).to receive(:initialize_transaction).and_return(transaction)
    allow(::Product).to receive(:where).and_return([product1, product2])
    allow(::Product).to receive(:find).with(1).and_return(product1)
    allow(::Product).to receive(:find).with(2).and_return(product2)
  end

  describe '#call' do
    it 'returns the authorization URL from the transaction' do
      expect(service_call).to eq('https://paystack.com/auth_url')
    end

    it 'initializes a transaction with correct parameters' do
      service_call
      expect(paystack_client).to have_received(:initialize_transaction).with(
        hash_including(amount: 5000, email: 'user@example.com', currency: 'USD')
      )
    end
  end

  describe 'helper methods' do
    describe '#paystack_transaction_params' do
      it 'constructs correct parameters for a one-time payment' do
        service = described_class.new(account:, user:, cart:, payment_mode:,
                                      currency:)
        params = service.send(:paystack_transaction_params)

        expect(params[:amount]).to eq(5000)
        expect(params[:email]).to eq('user@example.com')
        expect(params[:currency]).to eq('USD')
        expect(params[:callback_url]).to include('example.com')
        expect(params[:metadata]).to include(user_id: 42)
      end
    end

    describe '#amount' do
      it 'calculates the correct total amount' do
        service = described_class.new(account:, user:, cart:, payment_mode:,
                                      currency:)
        expect(service.send(:amount)).to eq(5000)
      end
    end

    describe '#paystack_acquisition_mode' do
      it 'returns "payment" when all products are one-time purchases' do
        service = described_class.new(account:, user:, cart:, payment_mode:,
                                      currency:)
        expect(service.send(:paystack_acquisition_mode)).to eq('payment')
      end

      it 'returns "plan" when products include subscriptions' do
        allow(product1).to receive(:acquisition_mode).and_return('subscription')
        service = described_class.new(account:, user:, cart:, payment_mode:,
                                      currency:)
        expect(service.send(:paystack_acquisition_mode)).to eq('plan')
      end
    end
  end
end
