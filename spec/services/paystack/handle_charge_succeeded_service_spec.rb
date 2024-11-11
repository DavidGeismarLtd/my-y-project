require 'rails_helper'

RSpec.describe Paystack::HandleChargeSucceededService do
  let(:account) { create(:account, :with_shop) }
  let(:user) { create(:user, account:) }
  let(:organization) { create(:organization, account:) }
  let(:paystack_event_data) do
    {
      'data' => {
        'id' => 'txn_123',
        'amount' => 1000,
        'metadata' => {
          'payment_link_id' => 1,
          'kind' => 'budget_addition',
          'user_id' => user.id,
          'organization_id' => organization.id,
          'requested_budget' => 5000
        }
      }
    }
  end
  let(:paystack_event) { create(:paystack_event, data: paystack_event_data, account:) }
  let(:service) { described_class.new(paystack_event:, account:) }

  describe '#call' do
    context 'when checkout kind is budget addition' do
      before do
        allow(service).to receive(:checkout_kind).and_return('budget_addition')
        allow(service).to receive(:create_training_budget_transaction!)
      end

      it 'creates a training budget transaction' do
        expect(service).to receive(:create_training_budget_transaction!)
        service.call
      end
    end

    context 'when payment link id is present' do
      before do
        allow(service).to receive(:payment_metadata).and_return({ payment_link_id: 1 })
        allow(::HandlePostPaymentLinkService).to receive(:call)
      end

      it 'calls HandlePostPaymentLinkService' do
        expect(::HandlePostPaymentLinkService).to receive(:call).with(
          payment_link_id: 1,
          payment_transaction: instance_of(PaymentTransaction)
        )
        service.call
      end
    end

    context 'when neither budget addition nor payment link id is present' do
      before do
        allow(service).to receive(:checkout_kind).and_return(nil)
        allow(service).to receive(:payment_metadata).and_return({})
        allow(service).to receive(:fulfill_order!)
      end

      it 'fulfills the order' do
        expect(service).to receive(:fulfill_order!)
        service.call
      end
    end

    it 'updates shop revenue' do
      allow(service).to receive(:update_shop_revenue)
      expect(service).to receive(:update_shop_revenue)
      service.call
    end
  end

  describe '#update_shop_revenue' do
    it 'updates the shop revenue' do
      expect(account.shop).to receive(:update_revenue).with(1000, 0)
      service.send(:update_shop_revenue)
    end
  end

  describe '#payment_transaction' do
    it 'creates a new payment transaction' do
      expect { service.send(:payment_transaction) }.to change { PaymentTransaction.count }.by(1)
    end
  end
end
