require 'rails_helper'

RSpec.describe Stripe::CheckoutSessionCompletedService do
  describe '.call' do
    let(:account) do
      create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr)
    end

    let(:shop) do
      create(
        :shop,
        account:,
        current_month_revenue: 100,
        total_revenue: 100
      )
    end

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
          shop_id: shop.id
        )
      )
    end

    let(:stripe_event) do
      create(:stripe_event, account:)
    end

    let(:customer) do
      create(
        :user,
        account:
      )
    end
    before do
      allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
      allow(OrderFulfillmentService).to receive(:call).and_return(nil)
      allow(Stripe::Checkout::Session).to receive(:retrieve).and_return(expanded_checkout_session)
      allow(Invoices::UpsertFromStripeService).to receive(:call).and_return(nil)
    end
    let(:subject) do
      Stripe::CheckoutSessionCompletedService.call(
        checkout_session: expanded_checkout_session,
        stripe_event:,
        account:
      )
    end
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
