require 'rails_helper'
require_relative 'shared_context'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::RegisterCustomerToLearningItemService do
  include_context 'lms_item_registration_shared_context'
  describe '.call' do
    context 'with payment_transaction' do
      let(:learning_item) { create(:group, account:) }
      let(:payment_transaction) do
        create(:payment_transaction, account:, stripe_event:, user: customer, shop:)
      end
      it 'creates a new registration with a payment transaction' do
        subject
        expect(Registration.last.user.id).to eq(customer.id)
        expect(Registration.last.group.id).to eq(learning_item.id)
        expect(Registration.last.payment_transaction.id).to eq(payment_transaction.id)
      end
    end
  end
end
