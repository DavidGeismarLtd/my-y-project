require 'rails_helper'
require_relative 'shared_context'

RSpec.describe Stripe::CheckoutSessionCompletedService do
  include_context 'checkout_session_completed_context'
  describe '.call' do
    context 'with a preexisting payment transaction' do
      before do
        create(
          :payment_transaction,
          account:,
          shop:,
          user: customer,
          stripe_event:,
          stripe_checkout_session: expanded_checkout_session,
          stripe_checkout_session_id: expanded_checkout_session['id']
        )
      end
      it 'does not update shop revenue' do
        subject
        expect(shop.current_month_revenue).to eq(100)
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
