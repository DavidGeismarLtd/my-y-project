require 'rails_helper'

RSpec.describe Stripe::Quotes::BuildLineItemsService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:user) { create(:user, account:) }
  let(:quote) { create(:quote, account:, user:) }
  let(:stripe_mode) { :test }
  let(:service) { described_class.new(quote:, stripe_mode:) }

  describe '#call' do
    subject { service.call }

    before do
      allow(Product).to receive(:find).with(line_item.product_id).and_return(product)
    end

    let(:line_item) { create(:line_item, line_itemable: quote, product:, quantity: 5, account:) }
    let!(:product) do
      create(:product, :without_callbacks, stripe_test_price_id:, stripe_test_product_id: 'prod_123', stripe_live_product_id: 'prod_123',
                                           stripe_live_price_id: 'test_price', acquisition_mode: 'payment', account:)
    end

    context 'when product has valid stripe data' do
      let(:stripe_test_price_id) { 'test_price' }
      it 'returns the correct line items' do
        expected_line_item = {
          price: product.stripe_test_price_id,
          quantity: line_item.quantity
        }

        expect(subject).to eq([expected_line_item])
      end
    end

    context 'when product is missing stripe data' do
      let(:stripe_test_price_id) { nil }

      it 'raises MissingStripeInformationForProduct error' do
        expect { subject }.to raise_error(Stripe::Quotes::MissingStripeInformationForProduct)
      end
    end

    context 'when product has tiered pricing' do
      let!(:product) do
        create(:product, :without_callbacks, stripe_test_product_id: 'prod_123', stripe_test_price_id: 'test_price', acquisition_mode: 'tiered',
                                             price_tiers:, account:, stripe_live_product_id: 'prod_123', stripe_live_price_id: 'test_price')
      end
      let(:price_tiers) do
        [
          { 'min' => 1, 'max' => 10, 'price_without_tax_cents' => 1000 },
          { 'min' => 11, 'max' => nil, 'price_without_tax_cents' => 900 }
        ]
      end

      before do
        allow(Stripe::Quotes::TieredUnitAmountCalculator).to receive(:call).with(product:,
                                                                                 quantity: line_item.quantity).and_return(1000)
        # for some unknown reason stripe_test_price_id cannot be set on the factory
        allow(product).to receive(:stripe_test_price_id).and_return('test_price')
        allow(Stripe::Quotes::TieredUnitAmountCalculator).to receive(:call).with(product:,
                                                                                 quantity: line_item.quantity).and_return(1000)
      end

      it 'returns the correct line items with volume pricing' do
        expected_line_item = {
          quantity: line_item.quantity,
          price_data: {
            product: product.stripe_test_product_id,
            unit_amount_decimal: 1000,
            currency: account.default_currency_code
          }
        }

        expect(subject).to eq([expected_line_item])
      end
    end
  end
end
