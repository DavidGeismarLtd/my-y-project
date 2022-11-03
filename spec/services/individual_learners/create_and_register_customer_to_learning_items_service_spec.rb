require 'rails_helper'

RSpec.describe IndividualLearners::CreateAndRegisterCustomerToLearningItemsService do
  let(:account) { create(:account, :with_global_config) }
  let(:shop) { create(:shop, account: account) }
  let(:customer) { create(:user, :customer, account: account) }
  let(:locale) { 'fr' }
  let(:product) do
    create(
      :product,
      learning_item: learning_item,
      account: account
    )
  end
  let(:program) do
    create(
      :program,
      :with_future_start_date_sessions,
      account: account
    )
  end
  let(:learning_item) do
    program.sessions.first
  end

  let(:stripe_event) { create(:stripe_event, account: account) }

  let(:payment_transaction) do
    create(
      :payment_transaction,
      account: account,
      stripe_event: stripe_event,
      user: customer,
      shop: shop
    )
  end

  let(:products_learning_items) do
    [
      {
        product: product.id,
        learning_item_global_id: learning_item.to_global_id.to_s
      }
    ]
  end

  subject do
    IndividualLearners::CreateAndRegisterCustomerToLearningItemsService.call(
      customer: customer,
      products_learning_items: products_learning_items,
      payment_transaction: payment_transaction,
      locale: 'fr'
    )
  end

  def mock_find_group_automation_service
    allow(FindGroupAutomationsService).to receive(:call).with(
      [learning_item]
    ).and_return([])
  end

  def mock_registration_service
    allow(IndividualLearners::RegisterCustomerToLearningItemsService).to receive(:call).with(
      customer: customer,
      products_learning_items: products_learning_items,
      payment_transaction: payment_transaction
    ).and_return(nil)
  end

  def mock_lms_user_registration_service
    allow(LmsUserCreationService).to receive(:call).with(
      user: customer,
      locale: 'fr',
      groups: []
    ).and_return(nil)
  end

  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    mock_registration_service
    mock_lms_user_registration_service
    mock_find_group_automation_service
  end

  it 'calls LmsUserCreationService' do
    expect(LmsUserCreationService).to receive(:call).with(
      user: customer,
      locale: 'fr',
      groups: []
    ).and_return(nil)
    subject
  end

  it 'calls RegisterCustomerToLearningItemService' do
    expect(IndividualLearners::RegisterCustomerToLearningItemsService).to receive(:call).with(
      customer: customer,
      products_learning_items: products_learning_items,
      payment_transaction: payment_transaction
    ).and_return(nil)
    subject
  end
end
