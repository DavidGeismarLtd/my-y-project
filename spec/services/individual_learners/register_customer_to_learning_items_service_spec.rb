require 'rails_helper'

RSpec.describe IndividualLearners::RegisterCustomerToLearningItemsService do
  let(:account) { create(:account, :with_global_config) }
  let(:customer) { create(:user, account: account) }
  let(:customer_id) { customer.id }
  let(:product1) { create(:product, account: account, user_deactivation_period_in_days: nil) }
  let(:product2) { create(:product, account: account, user_deactivation_period_in_days: nil) }
  let(:program1) { create(:program, account: account) }
  let(:program2) { create(:program, account: account) }
  let(:shop) { create(:shop, account: account) }
  let(:stripe_event) { create(:stripe_event, account: account) }
  let(:product_learning_items) do
    [
      {
        product_id: product1.id,
        learning_item_global_id: program1.to_global_id.to_s
      }
    ]
  end
  let(:payment_transaction) do
    create(
      :payment_transaction,
      account: account,
      user: customer,
      shop: shop,
      stripe_event: stripe_event
    )
  end
  let(:payment_transaction_id) { payment_transaction.id }
  subject do
    IndividualLearners::RegisterCustomerToLearningItemsService.call(
      payment_transaction_id: payment_transaction_id,
      customer_id: customer_id,
      product_learning_items: product_learning_items
    )
  end

  context 'when success' do
    context 'with one learning_item_product' do
      it 'calls RegisterCustomerToLearningItemService with correct arg once' do
        expect(
          IndividualLearners::RegisterCustomerToLearningItemService
        ).to receive(:call).with({
                                   customer_id: customer_id,
                                   product_id: product1.id,
                                   payment_transaction_id: payment_transaction_id,
                                   learning_item_global_id: program1.to_global_id.to_s
                                 }).once
        subject
      end
    end
    context 'with two learning_item_products' do
      let(:product_learning_items) do
        [
          {
            product_id: product1.id,
            learning_item_global_id: program1.to_global_id.to_s
          },
          {
            product_id: product2.id,
            learning_item_global_id: program2.to_global_id.to_s
          }

        ]
      end
      it 'calls RegisterCustomerToLearningItemService with correct arg twice' do
        expect(
          IndividualLearners::RegisterCustomerToLearningItemService
        ).to receive(:call).twice
        subject
      end
    end
  end
end
