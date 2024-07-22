require 'rails_helper'
require_relative 'shared_context'
RSpec.describe IndividualLearners::RegisterLearnerToLearningItemsService, use_truncation: true do
  include_context 'register_learner_to_learning_items_context'
  describe '.call' do
    context 'with two products' do
      let(:product_1) do
        create(:product, learning_item: program, account:,
                         sessions_selection_mode: 'automatic_next_earliest_future_start_date')
      end
      let(:product_2) do
        create(:product, learning_item: program, account:,
                         sessions_selection_mode: 'automatic_next_earliest_future_start_date')
      end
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
        expect(LearningManagementSystems::RegisterLearnerToLearningItemService).to receive(:call).twice
        subject
      end
    end
  end
end
