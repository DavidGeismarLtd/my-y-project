# spec/services/paystack/build_products_metadata_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::BuildProductsMetadataService do
  let(:line_itemable) { instance_double('Order', account:, line_items: [line_item1, line_item2]) }
  let(:account) { instance_double('Account') }
  let(:paystack_mode) { 'test' }
  let(:line_item1) { instance_double('LineItem', product_id: 1, quantity: 2) }
  let(:line_item2) { instance_double('LineItem', product_id: 2, quantity: 1) }
  let(:product1) { instance_double('Product', id: 1, learning_item_global_id: 'gid://app/Product/1') }
  let(:product2) { instance_double('Product', id: 2, learning_item_global_id: 'gid://app/Product/2') }

  subject(:service_call) do
    described_class.call(line_itemable:, paystack_mode:)
  end

  before do
    allow(Product).to receive(:find).with(1).and_return(product1)
    allow(Product).to receive(:find).with(2).and_return(product2)
  end

  describe '#call' do
    it 'builds metadata for each line item and returns it as JSON' do
      expected_metadata = [
        {
          product_id: 1,
          learning_item_global_id: 'gid://app/Product/1',
          quantity: 2
        },
        {
          product_id: 2,
          learning_item_global_id: 'gid://app/Product/2',
          quantity: 1
        }
      ].to_json

      expect(service_call).to eq(expected_metadata)
    end

    it 'fetches the correct products for each line item' do
      service_call
      expect(Product).to have_received(:find).with(1)
      expect(Product).to have_received(:find).with(2)
    end
  end
end
