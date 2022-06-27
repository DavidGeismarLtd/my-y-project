require 'rails_helper'

RSpec.describe IndividualLearners::CreateAndRegisterCustomerToLearningItemsService do
  let(:customer_id) { 1 }
  let(:locale) { 'fr' }
  let(:product_id) { 2 }
  let(:payment_transaction_id) { 1 }
  let(:product_learning_items) do
    [{
      learning_item_global_id: learning_item_global_id,
      product_id: product_id
    }]
  end
  let(:learning_item_global_id) { 'gid://yunoo/Program/63' }
  let(:organization_id) { 1 }
  let(:group_ids) do
    [1]
  end

  subject do
    IndividualLearners::CreateAndRegisterCustomerToLearningItemsService.call(
      customer_id: customer_id,
      product_learning_items: product_learning_items,
      payment_transaction_id: payment_transaction_id,
      locale: 'fr'
    )
  end

  def mock_register_collaborator_service
    allow(IndividualLearners::RegisterCollaboratorToLearningItemService).to receive(:call).with(
      product_learning_items: product_learning_items,
      payment_transaction_id: payment_transaction_id
    ).and_return(nil)
  end

  def mock_find_group_automation_service(return_value)
    allow(FindGroupIdsAutomationsService).to receive(:call).with(
      learning_item_global_ids: ['gid://yunoo/Program/63']
    ).and_return(return_value)
  end

  def mock_lms_user_registration_service
    allow(LmsUserCreationService).to receive(:call).with(
      user_id: 1,
      locale: 'fr',
      group_ids: []
    ).and_return(nil)
  end

  context 'without groups' do
    it 'calls LmsUserCreationService' do
      mock_find_group_automation_service([])
      mock_register_collaborator_service
      expect(LmsUserCreationService).to receive(:call).with(
        user_id: 1,
        locale: 'fr',
        group_ids: []
      ).and_return(nil)
      subject
    end
  end

  context 'with groups' do
    it 'calls LmsUserCreationService with group params' do
      mock_find_group_automation_service([1])
      mock_register_collaborator_service
      expect(LmsUserCreationService).to receive(:call).with(
        user_id: 1,
        group_ids: [1],
        locale: 'fr'
      )
      subject
    end
  end

  it 'calls RegisterCustomerToLearningItemsService' do
    mock_find_group_automation_service([])
    mock_lms_user_registration_service
    expect(IndividualLearners::RegisterCustomerToLearningItemsService).to receive(:call).with(
      customer_id: 1,
      product_learning_items: product_learning_items,
      payment_transaction_id: payment_transaction_id
    ).and_return(nil)
    subject
  end
end
