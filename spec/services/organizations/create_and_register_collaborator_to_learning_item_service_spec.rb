require 'rails_helper'

RSpec.describe Organizations::CreateAndRegisterCollaboratorToLearningItemService do
  let(:lms_type) { 'three_sixty_learning' }
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr, lms_type:)
  end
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
      :three_sixty_learning_program,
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
      [product], account, organization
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
      allow(LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService).to receive(:call).with({
                                                                                                             user: collaborator,
                                                                                                             locale: 'fr',
                                                                                                             groups: []
                                                                                                           }).and_return(nil)
    when 'moodle'
      allow(LearningManagementSystems::Moodle::FindOrCreateUserService).to receive(:call).with({
                                                                                                 user: collaborator
                                                                                               }).and_return(nil)
    when 'rise_up'
      allow(LearningManagementSystems::RiseUp::FindOrCreateUserService).to receive(:call).with({
                                                                                                 user: collaborator,
                                                                                                 groups: []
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
    it 'calls ThreeSixtyLearning::FindOrCreateUserService' do
      expect(LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService).to receive(:call).with({
                                                                                                              user: collaborator,
                                                                                                              locale: 'fr',
                                                                                                              groups: []
                                                                                                            }).and_return(nil)
      subject
    end
  end

  context 'with rise_up account' do
    let(:lms_type) { 'rise_up' }
    it 'calls RiseUp::FindOrCreateUserServices' do
      expect(LearningManagementSystems::RiseUp::FindOrCreateUserService).to receive(:call).with({
                                                                                                  user: collaborator,
                                                                                                  groups: []
                                                                                                }).and_return(nil)
      subject
    end
  end

  context 'with moodle account' do
    let(:lms_type) { 'moodle' }
    it 'calls Moodle::FindOrCreateUserServices' do
      expect(LearningManagementSystems::Moodle::FindOrCreateUserService).to receive(:call).with({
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
