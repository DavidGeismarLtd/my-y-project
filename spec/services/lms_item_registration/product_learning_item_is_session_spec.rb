require 'rails_helper'
require_relative 'shared_context'

RSpec.describe LmsItemRegistrationService do
  include_context 'lms_item_registration_shared_context'
  describe '.call' do
    context 'learning_item is a group' do
      let(:learning_item) { create(:group, account: account) }
      it 'creates a new registration' do
        subject
        expect(Registration.last.user.id).to eq(customer.id)
        expect(Registration.last.group.id).to eq(learning_item.id)
        expect(Registration.last.payment_transaction.id).to eq(payment_transaction.id)
      end
    end
  end
end
