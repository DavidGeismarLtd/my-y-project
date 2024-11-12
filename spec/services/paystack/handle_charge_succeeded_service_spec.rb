require 'rails_helper'

RSpec.describe Paystack::HandleChargeSucceededService do
  let(:account) { create(:account, :with_shop, :with_global_config, :with_default_currency_usd) }
  let(:user) { create(:user, account:) }
  let(:organization) { create(:organization, account:) }
  let(:paystack_event) do
    create(
      :paystack_event,
      account:,
      data: {
        data: {
          amount: 1000,
          domain: 'test',
          metadata:
        }
      }
    )
  end
  let(:service) { described_class.new(paystack_event:, account:) }
  let(:metadata) do
    {
      user_id: user.id,
      user_locale: 'fr'
    }
  end
  it 'updates shop revenue' do
    allow(OrderFulfillmentService).to receive(:call).and_return(nil)
    expect(account.shop).to receive(:update_revenue).with(1000, 0)
    service.call
  end

  it 'creates a payment transaction' do
    allow(OrderFulfillmentService).to receive(:call).and_return(nil)
    service.call
    pt = PaymentTransaction.last
    expect(pt.user).to eq(user)
    expect(pt.account).to eq(account)
    expect(pt.total_with_tax_cents).to eq(1000)
  end

  context 'when checkout_kind is budget_addition' do
    let(:metadata) do
      {
        organization_id: organization.id,
        user_id: user.id,
        kind: 'budget_addition',
        requested_budget: 2000,
        user_locale: 'fr'
      }
    end
    it 'creates a training budget transaction' do
      service.call
      transaction = TrainingBudgetTransaction.last
      expect(transaction.account).to eq(account)
      expect(transaction.organization).to eq(organization)
    end
  end

  context 'when payment_metadata has payment_link_id' do
    let(:metadata) do
      {
        user_id: user.id,
        payment_link_id: '1234',
        user_locale: 'fr'
      }
    end
    it 'handles post payment link' do
      expect(::HandlePostPaymentLinkService).to receive(:call).with(
        payment_link_id: '1234',
        payment_transaction: an_instance_of(PaymentTransaction)
      )
      service.call
    end
  end

  context 'when payment_metadata has no payment_link_id' do
    let(:metadata) do
      {
        user_id: user.id,
        user_locale: 'fr'
      }
    end

    it 'fulfills order' do
      expect(OrderFulfillmentService).to receive(:call).with(
        payment_transaction: an_instance_of(PaymentTransaction),
        user:
      )
      service.call
    end
  end
end
