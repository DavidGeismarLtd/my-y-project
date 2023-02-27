require 'rails_helper'
require_relative 'shared_context'
RSpec.describe IndividualLearners::RegisterLearnerToLearningItemsService do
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
      context 'with 360Learning account' do
        let(:lms_type) { 'three_sixty_learning' }
        it 'calls item registration service with the right group item_global_id' do
          expect(LearningManagementSystems::ThreeSixtyLearning::RegisterLearnerToLearningItemService).to receive(:call).with({
                                                                                                                               learning_item: session,
                                                                                                                               learner:,
                                                                                                                               product: product_session,
                                                                                                                               payment_transaction:,
                                                                                                                               organization_credit: nil
                                                                                                                             })
          subject
        end
      end
      context 'with moodle account' do
        let(:lms_type) { 'moodle' }
        it 'calls item registration service with the right group item_global_id' do
          expect(LearningManagementSystems::Moodle::RegisterLearnerToLearningItemService).to receive(:call).with({
                                                                                                                   learning_item: session,
                                                                                                                   learner:,
                                                                                                                   product: product_session,
                                                                                                                   payment_transaction:,
                                                                                                                   organization_credit: nil
                                                                                                                 })
          subject
        end
      end
    end
  end
end
