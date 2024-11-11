# spec/services/paystack/payment_mode_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::PaymentModeService do
  let(:product1) { instance_double('Product', payment_mode: 'one_time', acquisition_mode: 'purchase') }
  let(:product2) { instance_double('Product', payment_mode: 'one_time', acquisition_mode: 'purchase') }
  let(:product3) { instance_double('Product', payment_mode: 'subscription', acquisition_mode: 'subscription') }
  let(:products) { [product1, product2] }

  subject(:service_call) { described_class.call(products) }

  describe '#call' do
    context 'when all products have the same payment mode and acquisition mode' do
      it 'returns the payment mode' do
        expect(service_call).to eq('one_time')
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
      let(:product2) { instance_double('Product', payment_mode: 'one_time', acquisition_mode: 'subscription') }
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
