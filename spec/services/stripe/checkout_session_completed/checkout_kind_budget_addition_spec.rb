require 'rails_helper'
require_relative 'shared_context'

RSpec.describe Stripe::CheckoutSessionCompletedService do
  include_context 'checkout_session_completed_context'
  describe '.call' do
    context 'checkout kind budget addition' do
      let(:organization) { create(:organization, account: account) }
      let(:expanded_checkout_session) do
        build(
          :stripe_checkout_session,
          amount_total: 100,
          payment_intent: build(
            :stripe_payment_intent,
            application_fee_amount: 50
          ),
          metadata: build(
            :stripe_metadata,
            user_id: customer.id,
            shop_id: shop.id,
            organization_id: organization.id,
            kind: 'budget_addition',
            requested_budget: 200
          )
        )
      end

      it 'does update shop revenue' do
        subject
        expect(shop.reload.total_revenue).to eq(200)
        expect(shop.reload.total_application_fee_amount).to eq(50)
      end

      it 'creates a new payment_transaction' do
        expect { subject }.to change { PaymentTransaction.count }.by(1)
      end

      it 'creates a training_budget_transaction' do
        subject
        training_budget_tr = TrainingBudgetTransaction.last
        expect(training_budget_tr.organization_id).to eq(organization.id)
        expect(training_budget_tr.total_cents).to eq(200)
      end
    end
  end
end
