require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::FindOrCreateUserService do
  describe '.call' do
    let(:account) { create(:account, :with_global_config, lms_type: 'rise_up') }
    let(:shop) { create(:shop, account:) }
    let(:user) { create(:user, :customer, lms_id:, account:) }
    let(:locale) { :en }
    let(:groups) { [] }
    subject do
      described_class.call(
        user:
      )
    end
    before do
      allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    end

    context 'user already exists on RiseUp' do
      let(:lms_id) { '123' }
      before do
        allow(LearningManagementSystems::RiseUp::FindUserService).to receive(:call).with(user:).and_return({ id: '1' })
      end
      it 'should not call CreateUserService', :clean_db do
        expect(LearningManagementSystems::RiseUp::CreateUserService).not_to receive(:call)
        subject
      end
    end

    context 'user doesnt exist on RiseUp', :clean_db do
      let(:lms_id) { nil }
      let(:user_activation_date) { nil }
      before do
        allow(LearningManagementSystems::RiseUp::FindUserService).to receive(:call).and_return(nil)
      end

      it 'should call CreateUserService', :clean_db do
        expect(LearningManagementSystems::RiseUp::CreateUserService).to receive(:call).with(
          user:,
          user_activation_date:
        )
        subject
      end
    end
  end
end
