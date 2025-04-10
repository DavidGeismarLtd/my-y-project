require 'rails_helper'
require_relative 'shared_context'
RSpec.describe IndividualLearners::RegisterLearnerToLearningItemsService, use_truncation: true do
  include_context 'register_learner_to_learning_items_context'
  describe '.call' do
    context 'with one product associated to a session' do
      let(:product_session) { create(:product, learning_item: session, account:) }
      let(:products_learning_items) do
        [{
          product_id: product_session.id,
          learning_item_global_id: session.to_global_id.to_s
        }]
      end
      it 'calls item registration service with the right group item_global_id' do
        expect(LearningManagementSystems::RegisterLearnerToLearningItemService).to receive(:call).with({
                                                                                                         invoice: nil,
                                                                                                         learning_item: session,
                                                                                                         learner:,
                                                                                                         product: product_session,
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
