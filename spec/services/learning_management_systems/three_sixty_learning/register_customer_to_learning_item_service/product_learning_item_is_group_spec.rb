require 'rails_helper'
require_relative 'shared_context'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::RegisterCustomerToLearningItemService do
  include_context 'lms_item_registration_shared_context'
  describe '.call' do
    context 'learning_item is a group' do
      let(:learning_item) { create(:group, account:) }
      it 'creates a new registration' do
        subject
        expect(Registration.last.user.id).to eq(customer.id)
        expect(Registration.last.group.id).to eq(learning_item.id)
        expect(Registration.last.payment_transaction).to eq(nil)
      end
    end
  end
end
