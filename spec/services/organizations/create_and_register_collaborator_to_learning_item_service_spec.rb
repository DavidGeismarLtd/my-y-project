require 'rails_helper'

RSpec.describe Organizations::CreateAndRegisterCollaboratorToLearningItemService do
  let(:account) { create(:account, :with_global_config) }
  let(:organization) { create(:organization, account:) }
  let(:shop) { create(:shop, account:) }
  let(:collaborator) { create(:collaborator, account:) }
  let(:locale) { 'fr' }
  let(:product) do
    create(
      :product,
      learning_item:,
      account:
    )
  end
  let(:program) do
    create(
      :program,
      :with_future_start_date_sessions,
      account:
    )
  end
  let(:learning_item) do
    program.sessions.first
  end

  subject do
    Organizations::CreateAndRegisterCollaboratorToLearningItemService.call(
      organization:,
      collaborator:,
      learning_item:,
      product:,
      locale: 'fr'
    )
  end

  def mock_find_group_automation_service
    allow(FindGroupAutomationsService).to receive(:call).with(
      [product]
    ).and_return([])
  end

  def mock_registration_service
    allow(Organizations::RegisterCollaboratorToLearningItemService).to receive(:call).with({
                                                                                             collaborator:,
                                                                                             learning_item:,
                                                                                             product:,
                                                                                             organization:
                                                                                           }).and_return(nil)
  end

  def mock_lms_user_registration_service
    allow(LmsUserCreationService).to receive(:call).with({
                                                           user: collaborator,
                                                           locale: 'fr',
                                                           groups: []
                                                         }).and_return(nil)
  end

  before do
    mock_registration_service
    mock_lms_user_registration_service
    mock_find_group_automation_service
  end

  it 'calls LmsUserCreationService' do
    expect(LmsUserCreationService).to receive(:call).with({
                                                            user: collaborator,
                                                            locale: 'fr',
                                                            groups: []
                                                          }).and_return(nil)
    subject
  end

  it 'calls RegisterCollaboratorToLearningItemService' do
    expect(Organizations::RegisterCollaboratorToLearningItemService).to receive(:call).with({
                                                                                              collaborator:,
                                                                                              learning_item:,
                                                                                              product:,
                                                                                              organization:
                                                                                            }).and_return(nil)
    subject
  end
end
