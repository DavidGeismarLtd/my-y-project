require 'rails_helper'

RSpec.describe LearningManagementSystems::Moodle::FindOrCreateUserService do
  let(:account) do
    create(:account, :moodle, :with_global_config, :with_default_currency_eur, :with_default_language_fr)
  end
  let(:user) do
    create(:user, :customer, account:)
  end
  before do
    allow(LearningManagementSystems::Moodle::FindUserService).to receive(:call).with(user:).and_return(user_found)
    allow(LearningManagementSystems::Moodle::CreateUserService).to receive(:call).with(user:)
  end
  subject { described_class.call(user:) }

  describe '.call' do
    context 'when user already present on LMS' do
      let(:user_found) { true }
      it 'should call FindUserService', :clean_db do
        expect(LearningManagementSystems::Moodle::FindUserService).to receive(:call).with(user:)
        subject
      end
      it 'should not call CreateUserService', :clean_db do
        expect(LearningManagementSystems::Moodle::CreateUserService).not_to receive(:call).with(user:)
        subject
      end
    end

    context 'when user already not found on LMS' do
      let(:user_found) { false }
      it 'should call FindUserService', :clean_db do
        expect(LearningManagementSystems::Moodle::FindUserService).to receive(:call).with(user:)
        subject
      end
      it 'should call CreateUserService', :clean_db do
        expect(LearningManagementSystems::Moodle::CreateUserService).to receive(:call).with(user:)
        subject
      end
    end
  end
end
