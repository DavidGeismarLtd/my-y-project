require 'rails_helper'
require_relative 'shared_context'

RSpec.describe Stripe::CheckoutSessionCompletedService do
  include_context 'checkout_session_completed_context'
  describe '.call' do
    context 'with no preexisting payment transaction' do
      it 'does update shop revenue' do
        subject
        expect(shop.reload.total_revenue).to eq(200)
        expect(shop.reload.total_application_fee_amount).to eq(50)
      end
      it 'creates a new payment_transaction' do
        expect { subject }.to change { PaymentTransaction.count }.by(1)
      end
      it 'starts the order_fullfillment process' do
        expect(OrderFulfillmentService).to receive(:call).with({
                                                                 payment_transaction: an_instance_of(PaymentTransaction),
                                                                 user: customer
                                                               })

        subject
      end
    end
  end
end
