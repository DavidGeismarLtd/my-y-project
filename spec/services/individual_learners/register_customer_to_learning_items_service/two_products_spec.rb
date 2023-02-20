require 'rails_helper'
require_relative 'shared_context'
RSpec.describe IndividualLearners::RegisterCustomerToLearningItemsService do
  include_context 'register_customer_to_learning_items_context'
  describe '.call' do
    context 'with two products' do
      let(:product_1) { create(:product, learning_item: program, account:) }
      let(:product_2) { create(:product, learning_item: program, account:) }
      let(:products_learning_items) do
        [{
          product_id: product_1.id,
          learning_item_global_id: open_session_for_program.to_global_id.to_s
        }, {
          product_id: product_2.id,
          learning_item_global_id: open_session_for_program.to_global_id.to_s
        }]
      end
      context 'with 360Learning account' do
        let(:lms_type) { 'three_sixty_learning' }
        it 'calls item registration service twice' do
          expect(LearningManagementSystems::ThreeSixtyLearning::RegisterCustomerToLearningItemService).to receive(:call).twice
          subject
        end
      end
      context 'with moodle account' do
        let(:lms_type) { 'moodle' }
        it 'calls item registration service twice' do
          expect(LearningManagementSystems::Moodle::RegisterCustomerToLearningItemService).to receive(:call).twice
          subject
        end
      end
    end
  end
end
