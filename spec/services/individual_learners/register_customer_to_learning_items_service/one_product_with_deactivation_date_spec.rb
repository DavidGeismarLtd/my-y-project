require 'rails_helper'
require_relative 'shared_context'
RSpec.describe IndividualLearners::RegisterCustomerToLearningItemsService do
  include_context 'register_customer_to_learning_items_context'
  describe '.call' do
    context 'with a product with a deactivation user date' do
      let(:product) do
        create(:product, learning_item: program, account: account)
      end
      let(:products_learning_items) do
        [{
          product_id: product.id,
          learning_item_global_id: open_session_for_program.to_global_id.to_s
        }]
      end
      it 'calls update user with the right deactivation date' do
        allow(IndividualLearners::RegisterCustomerToLearningItemService).to receive(:call).and_return(nil)
        expect_any_instance_of(Learning360::Client).to receive(:update_user).with('random_360_id',
                                                                                  { toDeactivateAt: (Date.today + 30.days).strftime('%Y-%m-%d') })
        subject
      end
    end
  end
end
