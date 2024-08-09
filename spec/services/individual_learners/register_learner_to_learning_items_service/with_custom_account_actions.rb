require 'rails_helper'
require_relative 'shared_context'
RSpec.describe IndividualLearners::RegisterLearnerToLearningItemsService, use_truncation: true do
  include_context 'register_learner_to_learning_items_context'
  describe '.call' do
    context 'with custom actions on specific account' do
      let(:lms_id) { nil }
      let(:groups) { [] }
      it 'should call specific class for account actions' do
        expect(CustomActions::OnLmsUserCreation::Prestashop).to receive(:call).with({
                                                                                      invoice: nil,
                                                                                      payment_transaction: nil,
                                                                                      user: customer
                                                                                    })
        subject
      end
    end
  end
end
