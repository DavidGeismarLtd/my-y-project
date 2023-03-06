require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::CreateUserService do
  let(:account) do
    create(:account, :three_sixty_learning)
  end
  let!(:global_config) do
    create(:global_config, account:)
  end
  let(:user) do
    create(:user, :customer, account:)
  end
  before do
    allow(account).to receive(:lms_client).and_return(
      stub(create_or_invite_user: stub(status: 'user_created'))
    )
  end

  describe '.call' do
    context 'without attributes' do
      context 'when email is available' do
        it 'should update the user with the lms_id and the response status' do
          described_class.call(user:)
          expect(user.reload.lms_id).to eq('lms_id')
          expect(user.reload.lms_creation_status).to eq('success')
        end
      end

      context 'when email is unavailable' do
        it 'should create the user with an alias' do
          expect(user.reload.lms_email).to eq('davidgeismar+testaccount@gmail.com')
        end
      end

      context 'when lms call fails' do
        it 'should not update lms_id nor lms_creation_status' do
          expect(user.reload.lms_id).to eq(nil)
          expect(user.lms_creation_status).to eq(nil)
        end
      end
    end
  end
end
