require 'rails_helper'
require_relative 'shared_context'
RSpec.describe IndividualLearners::RegisterCustomerToLearningItemsService do
  include_context 'register_customer_to_learning_items_context'
  describe '.call' do
    context 'with two products' do
      let(:product_1) { create(:product, learning_item: program, account: account) }
      let(:product_2) { create(:product, learning_item: program, account: account) }
      let(:products_learning_items) do
        [{
          product_id: product_1.id,
          learning_item_global_id: open_session_for_program.to_global_id.to_s
        }, {
          product_id: product_2.id,
          learning_item_global_id: open_session_for_program.to_global_id.to_s
        }]
      end
      it 'calls item registration service twice' do
        expect(IndividualLearners::RegisterCustomerToLearningItemService).to receive(:call).twice
        subject
      end
    end
  end
end
