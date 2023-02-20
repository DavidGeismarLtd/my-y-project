require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::CreateUserService do
  describe '.call' do
    let(:account) { create(:account, :with_global_config, name: 'prestashop', lms_type: 'three_sixty_learning') }
    let(:shop) { create(:shop, account:) }
    let(:customer) { create(:user, :customer, lms_id:, account:) }
    let(:locale) { :en }
    let(:author) { create(:author, account:) }
    let(:program) { create(:program, account:, author:) }

    subject do
      described_class.call(
        user: customer,
        groups:,
        locale:
      )
    end
    before do
      allow(CustomActions::OnLmsUserCreation::Prestashop).to receive(:call).and_return(nil)
      allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
      allow_any_instance_of(Customer).to receive(:find_or_create_on_360).and_return(nil)
    end

    context 'user already exists on 360Learning' do
      let(:lms_id) { '123' }
      context 'with groups' do
        let(:group) { create(:group, account:) }
        let(:groups) { [group] }
        it 'should call  add_to_groups_on_360 with groups' do
          expect_any_instance_of(Customer).to receive(:add_to_groups_on_360).with(groups)
          subject
        end
      end

      context 'without groups' do
        let(:groups) { [] }
        it 'shouldnt call anything' do
          customer.should_not_receive(:add_to_groups_on_360).with([])
          subject
        end
      end
    end

    context 'user doesnt exist on 360Learning' do
      let(:lms_id) { nil }
      context 'with groups' do
        let(:group) { create(:group, account:) }
        let(:groups) { [group] }
        it 'should call find_or_create_on_360 with the associated groups' do
          expect_any_instance_of(Customer).to receive(:find_or_create_on_360).with(
            lang: locale,
            groups: ::ThreeSixtyLearning::Group.params_for_lms(groups)
          )
          subject
        end
      end

      context 'without groups' do
        let(:groups) { [] }
        it 'should call find_or_create_on_360 without the associated groups' do
          expect_any_instance_of(Customer).to receive(:find_or_create_on_360).with(
            lang: locale,
            groups: ::ThreeSixtyLearning::Group.params_for_lms(groups)
          )
          subject
        end
      end
    end

    context 'some specific actions should be performed for some account' do
      let(:lms_id) { nil }
      let(:groups) { [] }
      it 'should call specific class for account actions' do
        expect(CustomActions::OnLmsUserCreation::Prestashop).to receive(:call).with({
                                                                                      payment_transaction: nil,
                                                                                      user: customer
                                                                                    })
        subject
      end
    end

    context 'even if specific account action raise it doesnt break the app but just notify sentry' do
      let(:lms_id) { nil }
      let(:groups) { [] }
      before do
        allow(CustomActions::OnLmsUserCreation::Prestashop).to receive(:call).and_raise('boom')
      end
      it 'should call specific class for account actions' do
        expect(Sentry).to receive(:capture_exception)
        subject
      end
    end
  end
end
