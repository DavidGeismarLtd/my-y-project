require 'rails_helper'

RSpec.describe Stripe::ReconcileProductsLearningItemsService do
  describe '.call' do
    let(:stripe_price_id) { 'some_price_id' }
    let(:account) { create(:account, :with_global_config, :with_default_language_fr, :with_default_currency_eur) }
    let(:product) { create(:product, account: account) }
    let(:metadata) do
      [{
        product_id: product.id,
        learning_item_global_id: 'some_global_id',
        stripe_price_id:,
        quantity: 1
      }]
    end
    let(:checkout_session_data) do
      [{
        'price' => {
          'id' => 'some_price_id'
        },
        'quantity' => 4
      }]
    end
    subject do
      Stripe::ReconcileProductsLearningItemsService.call(
        metadata,
        checkout_session_data
      )
    end
    context 'with stripe_price_id absent from product_learning_item' do
      let(:stripe_price_id) { nil }
      it 'uses the quantity from product_learning_item' do
        expect(subject).to match([{
                                product_id: an_instance_of(Integer),
                                learning_item_global_id: 'some_global_id',
                                stripe_price_id: nil,
                                quantity: 1
                              }])
      end
    end

    context 'with quantity in checkout session data different from quantity in metadat' do
      it 'returns the reconciled products learning items with the right quantity' do
        expect(subject).to match([{
                                product_id: an_instance_of(Integer),
                                learning_item_global_id: 'some_global_id',
                                stripe_price_id: 'some_price_id',
                                quantity: 4
                              }])
      end
    end
  end
end
