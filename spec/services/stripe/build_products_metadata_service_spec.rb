require 'rails_helper'

RSpec.describe Stripe::BuildProductsMetadataService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:user) { create(:user, account:) }
  let(:quote) { create(:quote, account:, user:) }
  let(:stripe_mode) { :test }
  let(:service) { described_class.new(line_itemable: quote, stripe_mode:) }

  describe '#call' do
    subject { service.call }

    before do
      allow(Product).to receive(:find).with(line_item.product_id).and_return(product)
      allow(product).to receive(:learning_item_global_id).and_return('global_id_1')
    end

    let(:line_item) { create(:line_item, line_itemable: quote, product:, account:) }
    let(:product) { create(:product, account:, stripe_test_price_id: 'price_123') }

    it 'builds correct metadata for products' do
      expected_metadata = [
        {
          product_id: line_item.product_id,
          learning_item_global_id: product.learning_item_global_id,
          quantity: line_item.quantity
        }
      ].to_json

      expect(subject).to eq(expected_metadata)
    end

    context 'when product is missing stripe data' do
      before do
        allow(product).to receive(:stripe_test_price_id).and_return(nil)
      end

      it 'raises MissingStripeInformationForProduct error' do
        expect { subject }.to raise_error(::Stripe::MissingStripeInformationForProduct)
      end
    end
  end
end
