# spec/services/paystack/payment_mode_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::PaymentModeService do
  let(:account)  { create(:account, :with_global_config, :with_default_currency_usd) }
  let(:product1) do
    create(:product, payment_mode: payment_mode_product_1, acquisition_mode: acquisition_mode_product_1, account:)
  end
  let(:product2) do
    create(:product, payment_mode: payment_mode_product_2, acquisition_mode: acquisition_mode_product_2, account:)
  end

  let(:payment_mode_product_1) { 'test' }
  let(:payment_mode_product_2) { 'test' }
  let(:acquisition_mode_product_1) { 'payment' }
  let(:acquisition_mode_product_2) { 'payment' }
  let(:service) { described_class.new([product1, product2]) }
  it 'returns the payment mode' do
    expect(service.call).to eq('test')
  end

  context 'with products with different payment modes' do
    let(:payment_mode_product_2) { 'live' }
    it 'raises PaymentModeMismatchError' do
      expect do
        service.call
      end.to raise_error(Paystack::PaymentModeMismatchError,
                         'you have products in your cart in different payment modes')
    end
  end

  context 'with products with different acquisition modes' do
    let(:acquisition_mode_product_2) { 'subscription' }
    it 'raises PaymentModeMismatchError' do
      expect do
        service.call
      end.to raise_error(Paystack::PaymentModeMismatchError,
                         'you have products in your cart in different acquisition modes')
    end
  end
end
