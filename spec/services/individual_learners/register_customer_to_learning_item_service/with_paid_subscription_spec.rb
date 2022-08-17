require 'rails_helper'
require_relative 'shared_context'

RSpec.describe IndividualLearners::RegisterCustomerToLearningItemService do
  include_context 'lms_item_registration_shared_context'
  describe '.call' do
    context 'with paid subscription' do
      let(:learning_item) { create(:group, account: account) }
      let(:payment_transaction) do
        create(
          :payment_transaction,
          account: account,
          stripe_event: stripe_event,
          user: customer,
          shop: shop,
          stripe_checkout_session: {
            subscription: 'stripe_subscription_id'
          }
        )
      end
      it 'creates a new registration with a payment transaction and a stripe_subscription_id' do
        subject
        expect(Registration.last.user.id).to eq(customer.id)
        expect(Registration.last.group.id).to eq(learning_item.id)
        expect(Registration.last.stripe_subscription_id).to eq('stripe_subscription_id')
        expect(Registration.last.payment_transaction.id).to eq(payment_transaction.id)
      end
    end
  end
end
