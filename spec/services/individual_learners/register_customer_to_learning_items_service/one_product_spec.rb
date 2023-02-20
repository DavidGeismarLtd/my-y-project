require 'rails_helper'
require_relative 'shared_context'
RSpec.describe IndividualLearners::RegisterCustomerToLearningItemsService do
  include_context 'register_customer_to_learning_items_context'
  describe '.call' do
    context 'with one product' do
      let(:product) { create(:product, learning_item: program, account:) }
      let(:products_learning_items) do
        [
          product_id: product.id,
          learning_item_global_id: open_session_for_program.to_global_id.to_s
        ]
      end

      context 'with 360Learning account' do
        let(:lms_type) { 'three_sixty_learning' }
        it 'calls item registration service with the right group item_global_id' do
          expect(LearningManagementSystems::ThreeSixtyLearning::RegisterCustomerToLearningItemService).to receive(:call).with({
                                                                                                                                customer:,
                                                                                                                                learning_item: open_session_for_program,
                                                                                                                                product:,
                                                                                                                                payment_transaction:,
                                                                                                                                organization_credit: nil
                                                                                                                              })
          subject
        end
      end
      context 'with moodle account' do
        let(:lms_type) { 'moodle' }
        it 'calls item registration service with the right group item_global_id' do
          expect(LearningManagementSystems::Moodle::RegisterCustomerToLearningItemService).to receive(:call).with({
                                                                                                                    customer:,
                                                                                                                    learning_item: open_session_for_program,
                                                                                                                    product:,
                                                                                                                    payment_transaction:,
                                                                                                                    organization_credit: nil
                                                                                                                  })
          subject
        end
      end
    end
  end
end
