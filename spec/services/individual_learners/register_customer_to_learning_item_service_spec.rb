require 'rails_helper'

RSpec.describe IndividualLearners::RegisterCustomerToLearningItemService do
  let(:account) { create(:account, :with_global_config) }
  let(:customer) { create(:user, account: account) }
  let(:customer_id) { customer.id }
  let(:product) { create(:product, account: account) }
  let(:program) { create(:program, account: account) }
  let(:product_id) { product.id }
  let(:learning_item_global_id) { program.to_global_id.to_s }
  let(:shop) { create(:shop, account: account) }
  let(:stripe_event) { create(:stripe_event, account: account) }
  let(:payment_transaction) do
    create(
      :payment_transaction,
      account: account,
      user: customer,
      shop: shop,
      stripe_event: stripe_event
    )
  end
  let(:payment_transaction_id) { payment_transaction.id }

  subject do
    IndividualLearners::RegisterCustomerToLearningItemService.call(
      payment_transaction_id: payment_transaction_id,
      customer_id: customer_id,
      product_id: product_id,
      learning_item_global_id: learning_item_global_id
    )
  end

  def mock_add_user_to_learning_item_on_lms
    allow_any_instance_of(Registration).to receive(
      :add_user_to_learning_item_on_lms
    ).and_return(nil)
  end

  context 'when success' do
    before do
      mock_add_user_to_learning_item_on_lms
    end
    it 'creates a new registration with correct data' do
      expect { subject }.to change { Registration.count }.by(1)
      registration = Registration.last
      expect(registration.access_status).to eq('granted')
      expect(registration.user).to eq(customer)
      expect(registration.program).to eq(program)
      expect(registration.payment_transaction).to eq(payment_transaction)
    end
  end

  context 'when errors' do
    pending
  end
end
