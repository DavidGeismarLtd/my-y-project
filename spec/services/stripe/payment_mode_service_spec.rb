require 'rails_helper'

RSpec.describe Stripe::PaymentModeService do
  describe '.call' do
    let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
    let(:product_test) { create(:product, :test_payment_mode, account:) }
    let(:product_live) { create(:product, :live_payment_mode, account:) }
    subject do
      Stripe::PaymentModeService.call(
        products
      )
    end

    context 'with one product in test mode' do
      let(:products) { [product_test] }
      it 'returns test' do
        expect(subject).to eq('test')
      end
    end

    context 'with one product in live mode' do
      let(:products) { [product_live] }

      it 'returns live' do
        expect(subject).to eq('live')
      end
    end
    context 'with one product in test mode and one product in live mode' do
      let(:products) { [product_live, product_test] }

      it 'raises PaymentModeMismatchError' do
        expect { subject }.to raise_error(Stripe::PaymentModeMismatchError)
      end
    end
  end
end
