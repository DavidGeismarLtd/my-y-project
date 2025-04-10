require 'rails_helper'
require_relative 'shared_context'

RSpec.describe IndividualLearners::RegisterLearnerToLearningItemsService, use_truncation: true do
  include_context 'register_learner_to_learning_items_context'
  describe '.call' do
    context 'with one product associated to a program' do
      let(:product_program) do
        create(:product, learning_item: program, account:,
                         sessions_selection_mode: 'automatic_next_earliest_future_start_date')
      end
      let(:products_learning_items) do
        [{
          product_id: product_program.id,
          learning_item_global_id: open_session_for_program.to_global_id.to_s
        }]
      end
      it 'calls item registration service with the right group item_global_id' do
        expect(LearningManagementSystems::RegisterLearnerToLearningItemService).to receive(:call).with({
                                                                                                         invoice: nil,
                                                                                                         learning_item: open_session_for_program,
                                                                                                         learner:,
                                                                                                         product: product_program,
                                                                                                         payment_transaction:,
                                                                                                         organization_credit: nil,
                                                                                                         subscription: nil,
                                                                                                         rationale: 'item_purchased',
                                                                                                         registration_request: nil
                                                                                                       })
        subject
      end
    end
  end
end
