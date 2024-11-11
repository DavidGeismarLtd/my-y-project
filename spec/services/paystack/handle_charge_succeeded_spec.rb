# spec/services/paystack/handle_charge_succeeded_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::HandleChargeSucceededService do
  let(:paystack_event) { instance_double('PaystackEvent', data: { 'data' => transaction_data }) }
  let(:account) { instance_double('Account', shop:) }
  let(:shop) { instance_double('Shop') }
  let(:transaction_data) do
    {
      'id' => 'paystack_transaction_123',
      'amount' => '10000',
      'metadata' => metadata
    }
  end
  let(:metadata) { { 'kind' => 'standard', 'user_id' => 1, 'organization_id' => 2 } }
  let(:payment_transaction) { instance_double('PaymentTransaction') }

  subject(:service_call) { described_class.call(paystack_event:, account:) }

  before do
    allow(shop).to receive(:update_revenue)
    allow(PaymentTransaction).to receive(:find_or_create_by!).and_return(payment_transaction)
    allow(::OrderFulfillmentService).to receive(:call)
    allow(::HandlePostPaymentLinkService).to receive(:call)
    allow(TrainingBudgetTransaction).to receive(:create!)
    allow(Rails.logger).to receive(:info)
  end

  describe '#call' do
    context 'when checkout kind is budget_addition' do
      let(:metadata) { { 'kind' => 'budget_addition', 'organization_id' => 2, 'requested_budget' => '5000' } }

      it 'creates a training budget transaction' do
        service_call
        expect(TrainingBudgetTransaction).to have_received(:create!).with(
          account:,
          organization_id: 2,
          payment_transaction:,
          total_cents: 5000
        )
      end
    end

    context 'when payment link ID is present' do
      let(:metadata) { { 'payment_link_id' => 'link_123' } }

      it 'calls HandlePostPaymentLinkService' do
        service_call
        expect(::HandlePostPaymentLinkService).to have_received(:call).with(
          payment_link_id: 'link_123',
          payment_transaction:
        )
      end
    end

    context 'when neither budget_addition nor payment link is present' do
      it 'fulfills the order' do
        service_call
        expect(::OrderFulfillmentService).to have_received(:call).with(
          payment_transaction:,
          user: nil
        )
      end
    end

    it 'updates the shop revenue' do
      service_call
      expect(shop).to have_received(:update_revenue).with(10_000, 0)
    end

    it 'logs a success message' do
      service_call
      expect(Rails.logger).to have_received(:info).with('CheckoutSessionCompletedService success')
    end
  end

  describe '#payment_transaction' do
    it 'creates or finds a payment transaction with correct attributes' do
      service_call
      expect(PaymentTransaction).to have_received(:find_or_create_by!).with(
        stripe_checkout_session_id: 'paystack_transaction_123'
      )
    end
  end
end
