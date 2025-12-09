require 'rails_helper'

RSpec.describe IndividualLearners::CreateAndRegisterLearnerToLearningItemsService do
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr, lms_type:,
                                                                                                 name: 'prestashop')
  end
  let(:lms_type) { 'three_sixty_learning' }
  let(:shop) { create(:shop, account:) }
  let(:learner) { create(:user, :customer, account:) }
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

  let(:stripe_event) { create(:stripe_event, account:) }

  let(:payment_transaction) do
    create(
      :payment_transaction,
      account:,
      stripe_event:,
      user: learner,
      shop:
    )
  end

  let(:products_learning_items) do
    [
      {
        product_id: product.id,
        learning_item_global_id: learning_item.to_global_id.to_s
      }
    ]
  end

  subject do
    IndividualLearners::CreateAndRegisterLearnerToLearningItemsService.call(
      invoice: nil,
      learner:,
      products_learning_items:,
      payment_transaction:,
      locale: 'fr',
      subscription: nil,
      registration_request: nil,
      rationale: 'item_purchased'
    )
  end

  def mock_find_group_automation_service
    allow(FindGroupAutomationsService).to receive(:call).with(
      [product], account
    ).and_return([])
  end

  def mock_registration_service
    allow(IndividualLearners::RegisterLearnerToLearningItemsService).to receive(:call).with({
                                                                                              invoice: nil,
                                                                                              learner:,
                                                                                              products_learning_items:,
                                                                                              payment_transaction:,
                                                                                              subscription: nil,
                                                                                              registration_request: nil,
                                                                                              rationale: 'item_purchased'
                                                                                            }).and_return(nil)
  end

  def mock_lms_user_registration_service
    case account.lms_type
    when 'three_sixty_learning'
      allow(LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService).to receive(:call).with({
                                                                                                             user: learner,
                                                                                                             locale: 'fr',
                                                                                                             groups: []
                                                                                                           }).and_return(nil)
    when 'moodle'
      allow(LearningManagementSystems::Moodle::FindOrCreateUserService).to receive(:call).with({
                                                                                                 user: learner
                                                                                               }).and_return(nil)
    when 'rise_up'
      allow(LearningManagementSystems::RiseUp::FindOrCreateUserService).to receive(:call).with({
                                                                                                 user: learner,
                                                                                                 groups: []
                                                                                               }).and_return(nil)
    end
  end

  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    mock_registration_service
    mock_lms_user_registration_service
    mock_find_group_automation_service
  end
  context 'with a moodle account' do
    let(:lms_type) { 'moodle' }
    it 'calls Moodle::FindOrCreateUserService' do
      expect(LearningManagementSystems::Moodle::FindOrCreateUserService).to receive(:call).with({
                                                                                                  user: learner
                                                                                                }).and_return(nil)
      subject
    end
  end

  context 'with a 360Learning account' do
    let(:lms_type) { 'rise_up' }
    it 'calls ThreeSixtyLearning::FindOrCreateUserService' do
      expect(LearningManagementSystems::RiseUp::FindOrCreateUserService).to receive(:call).with({
                                                                                                  user: learner,
                                                                                                  groups: [],
                                                                                                  user_activation_date: nil
                                                                                                }).and_return(nil)
      subject
    end
  end

  context 'with a 360Learning account' do
    let(:lms_type) { 'three_sixty_learning' }
    it 'calls ThreeSixtyLearning::FindOrCreateUserService' do
      expect(LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService).to receive(:call).with({
                                                                                                              user: learner,
                                                                                                              locale: 'fr',
                                                                                                              groups: []
                                                                                                            }).and_return(nil)
      subject
    end
  end

  context 'with custom account actions defined' do
    context 'on service success' do
      it 'should call specific class for account actions' do
        expect(CustomActions::OnLmsUserCreation::Prestashop).to receive(:call).with({
                                                                                      invoice: nil,
                                                                                      payment_transaction:,
                                                                                      user: learner
                                                                                    })
        subject
      end
    end
    context 'on service failure' do
      before do
        allow(CustomActions::OnLmsUserCreation::Prestashop).to receive(:call).and_raise('boom')
      end
      it 'should call specific class for account actions' do
        expect(Sentry).to receive(:capture_exception)
        subject
      end
    end
  end

  it 'calls RegisterLearnerToLearningItemService' do
    expect(IndividualLearners::RegisterLearnerToLearningItemsService).to receive(:call).with({
                                                                                               invoice: nil,
                                                                                               learner:,
                                                                                               products_learning_items:,
                                                                                               payment_transaction:,
                                                                                               subscription: nil,
                                                                                               rationale: "item_purchased",
                                                                                               registration_request: nil
                                                                                             }).and_return(nil)
    subject
  end
end
