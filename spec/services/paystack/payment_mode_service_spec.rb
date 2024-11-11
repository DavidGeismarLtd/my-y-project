# spec/services/paystack/payment_mode_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::PaymentModeService do
  let(:account) { create(:account, :with_default_currency_usd, :with_global_config, payment_processor: 'paystack') }
  let(:product1) { create(:product, payment_mode: 'test', acquisition_mode: 'payment', account:) }
  let(:product2) { create(:product, payment_mode: 'test', acquisition_mode: 'payment', account:) }
  let(:product3) { create(:product, payment_mode: 'live', acquisition_mode: 'subscription', account:) }
  let(:products) { [product1, product2] }

  subject(:service_call) { described_class.call(products) }

  describe '#call' do
    context 'when all products have the same payment mode and acquisition mode' do
      it 'returns the payment mode' do
        expect(service_call).to eq('payment')
      end
    end

    context 'when products have different payment modes' do
      let(:products) { [product1, product3] }

      it 'raises a PaymentModeMismatchError for payment mode mismatch' do
        expect { service_call }.to raise_error(
          Paystack::PaymentModeMismatchError,
          'you have products in your cart in different payment modes'
        )
      end
    end

    context 'when products have different acquisition modes' do
      let(:product2) { create(:product, account:, payment_mode: 'test', acquisition_mode: 'subscription') }
      let(:products) { [product1, product2] }

      it 'raises a PaymentModeMismatchError for acquisition mode mismatch' do
        expect { service_call }.to raise_error(
          Paystack::PaymentModeMismatchError,
          'you have products in your cart in different acquisition modes'
        )
      end
    end
  end
end
