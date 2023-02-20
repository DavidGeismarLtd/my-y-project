require 'rails_helper'

RSpec.describe Organizations::CreateAndRegisterCollaboratorToLearningItemService do
  let(:lms_type) { 'three_sixty_learning' }
  let(:account) { create(:account, :with_global_config, lms_type:) }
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
    case account.lms_type
    when 'three_sixty_learning'
      allow(LearningManagementSystems::ThreeSixtyLearning::CreateUserService).to receive(:call).with({
                                                                                                       user: collaborator,
                                                                                                       locale: 'fr',
                                                                                                       groups: []
                                                                                                     }).and_return(nil)
    when 'moodle'
      allow(LearningManagementSystems::Moodle::CreateUserService).to receive(:call).with({
                                                                                           user: collaborator
                                                                                         }).and_return(nil)
    end
  end

  before do
    mock_registration_service
    mock_lms_user_registration_service
    mock_find_group_automation_service
  end
  context 'with 360learning account' do
    let(:lms_type) { 'three_sixty_learning' }
    it 'calls LmsUserCreationService' do
      expect(LearningManagementSystems::ThreeSixtyLearning::CreateUserService).to receive(:call).with({
                                                                                                        user: collaborator,
                                                                                                        locale: 'fr',
                                                                                                        groups: []
                                                                                                      }).and_return(nil)
      subject
    end
  end

  context 'with moodle account' do
    let(:lms_type) { 'moodle' }
    it 'calls LmsUserCreationService' do
      expect(LearningManagementSystems::Moodle::CreateUserService).to receive(:call).with({
                                                                                            user: collaborator
                                                                                          }).and_return(nil)
      subject
    end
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
