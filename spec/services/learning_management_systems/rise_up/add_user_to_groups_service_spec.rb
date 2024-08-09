require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::AddUserToGroupsService do
  let(:account) do
    create(:account, :rise_up, :with_rise_up_global_config, :with_default_currency_eur, :with_default_language_fr)
  end
  let(:user) do
    create(:user, :customer, account:, lms_id: 'user-1')
  end
  subject { described_class.call(user:, groups:) }

  describe '.call' do
    context 'with no groups' do
      let(:groups) { [] }
      it 'should return the nil', clean_db: true do
        expect(subject).to eq(nil)
      end
    end

    context 'with 1 group' do
      let(:groups) do
        [
          create(:rise_up_group, lms_id: 'group-1', account:)
        ]
      end
      before do
        allow_any_instance_of(RiseUp::Client).to receive(:authenticate).and_return(true)
        allow_any_instance_of(RiseUp::Client).to receive(:register_users_to_group)
      end
      it 'should rexevie register_users_to_group one time', clean_db: true do
        expect_any_instance_of(RiseUp::Client).to receive(:register_users_to_group).once.with(
          'group-1',
          [
            {
              id: 'user-1'
            }
          ]
        )
        subject
      end
    end
    context 'with 2 group' do
      let(:groups) do
        [
          create(:rise_up_group, lms_id: 'group-1', account:),
          create(:rise_up_group, lms_id: 'group-2', account:)
        ]
      end
      before do
        allow_any_instance_of(RiseUp::Client).to receive(:register_users_to_group)
      end
      it 'should rexevie register_users_to_group two times', clean_db: true do
        allow_any_instance_of(RiseUp::Client).to receive(:register_users_to_group).with(
          'group-1',
          [
            {
              id: 'user-1'
            }
          ]
        )
        allow_any_instance_of(RiseUp::Client).to receive(:register_users_to_group).with(
          'group-2',
          [
            {
              id: 'user-1'
            }
          ]
        )
        subject
      end
    end
  end
end
