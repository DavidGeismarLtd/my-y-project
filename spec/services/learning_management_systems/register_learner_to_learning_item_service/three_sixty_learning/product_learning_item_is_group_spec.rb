require 'rails_helper'
require_relative '../shared_context'

RSpec.describe LearningManagementSystems::RegisterLearnerToLearningItemService do
  include_context 'lms_item_registration_shared_context'
  describe '.call' do
    context 'learning_item is a group' do
      let(:learning_item) { create(:three_sixty_learning_group, account:) }
      it 'creates a new registration' do
        subject
        expect(Registration.last.user.id).to eq(learner.id)
        expect(Registration.last.three_sixty_learning_group.id).to eq(learning_item.id)
        expect(Registration.last.payment_transaction).to eq(nil)
      end
      context 'with a subscription' do
        let(:subscription) { create(:subscription, account:) }
        it 'creates a new registration associated to the subscription' do
          subject
          expect(Registration.last.subscription.id).to eq(subscription.id)
        end
      end
    end
  end
end
