require 'rails_helper'

RSpec.describe IndividualLearners::CreateAndRegisterCustomerToLearningItemsService do
  let(:account) { create(:account, :with_global_config, lms_type:) }
  let(:lms_type) { 'three_sixty_learning' }
  let(:shop) { create(:shop, account:) }
  let(:customer) { create(:user, :customer, account:) }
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

  let(:stripe_event) { create(:stripe_event, account:) }

  let(:payment_transaction) do
    create(
      :payment_transaction,
      account:,
      stripe_event:,
      user: customer,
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
    IndividualLearners::CreateAndRegisterCustomerToLearningItemsService.call(
      customer:,
      products_learning_items:,
      payment_transaction:,
      locale: 'fr'
    )
  end

  def mock_find_group_automation_service
    allow(FindGroupAutomationsService).to receive(:call).with(
      [product]
    ).and_return([])
  end

  def mock_registration_service
    allow(IndividualLearners::RegisterCustomerToLearningItemsService).to receive(:call).with({
                                                                                               customer:,
                                                                                               products_learning_items:,
                                                                                               payment_transaction:
                                                                                             }).and_return(nil)
  end

  def mock_lms_user_registration_service
    case account.lms_type
    when 'three_sixty_learning'
      allow(LearningManagementSystems::ThreeSixtyLearning::CreateUserService).to receive(:call).with({
                                                                                                       payment_transaction:,
                                                                                                       user: customer,
                                                                                                       locale: 'fr',
                                                                                                       groups: []
                                                                                                     }).and_return(nil)
    when 'moodle'
      allow(LearningManagementSystems::ThreeSixtyLearning::CreateUserService).to receive(:call).with({
                                                                                                       user: customer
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
    it 'calls Moodle::CreateUserService' do
      expect(LearningManagementSystems::Moodle::CreateUserService).to receive(:call).with({
                                                                                            user: customer
                                                                                          }).and_return(nil)
      subject
    end
  end

  context 'with a 360Learning account' do
    let(:lms_type) { 'three_sixty_learning' }
    it 'calls ThreeSixtyLearning::CreateUserService' do
      expect(LearningManagementSystems::ThreeSixtyLearning::CreateUserService).to receive(:call).with({
                                                                                                        payment_transaction:,
                                                                                                        user: customer,
                                                                                                        locale: 'fr',
                                                                                                        groups: []
                                                                                                      }).and_return(nil)
      subject
    end
  end

  it 'calls RegisterCustomerToLearningItemService' do
    expect(IndividualLearners::RegisterCustomerToLearningItemsService).to receive(:call).with({
                                                                                                customer:,
                                                                                                products_learning_items:,
                                                                                                payment_transaction:
                                                                                              }).and_return(nil)
    subject
  end
end
