require 'rails_helper'

RSpec.describe Organizations::CreateAndRegisterCollaboratorToLearningItemService do
  let(:collaborator_id) { 1 }
  let(:locale) { 'fr' }
  let(:product_id) { 2 }
  let(:learning_item_global_id) { 'gid://yunoo/Program/63' }
  let(:organization_id) { 1 }
  let(:group_ids) do
    [1]
  end

  subject do
    Organizations::CreateAndRegisterCollaboratorToLearningItemService.call(
      organization_id: organization_id,
      collaborator_id: collaborator_id,
      product_id: product_id,
      learning_item_global_id: learning_item_global_id,
      locale: locale
    )
  end

  def mock_register_collaborator_service
    allow(Organizations::RegisterCollaboratorToLearningItemService).to receive(:call).with(
      collaborator_id: 1,
      product_id: 2,
      learning_item_global_id: 'gid://yunoo/Program/63',
      organization_id: 1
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
    expect(Organizations::RegisterCollaboratorToLearningItemService).to receive(:call).with(
      collaborator_id: 1,
      product_id: 2,
      learning_item_global_id: 'gid://yunoo/Program/63',
      organization_id: 1
    ).and_return(nil)
    subject
  end
end
