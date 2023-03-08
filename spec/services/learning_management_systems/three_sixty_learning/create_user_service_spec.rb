require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::CreateUserService do
  let(:account) do
    create(:account, :three_sixty_learning, name: 'the-account')
  end
  let!(:global_config) do
    create(:global_config, account:)
  end
  let(:user) do
    create(
      :user,
      :customer,
      account:,
      email: 'remigaillard@gmail.com',
      first_name: 'Remi',
      last_name: 'Gaillard',
      lms_email: nil
    )
  end

  describe '.call' do
    context 'without attributes' do
      context 'when email is available' do
        it 'should update the user with the lms_id and the response status' do
          described_class.call(user:)
          expect(user.reload.lms_id).to eq('random-lms-id')
          expect(user.reload.lms_creation_status).to eq('user_created')
        end
      end

      context 'when email is unavailable' do
        it 'should create the user with an alias' do
          allow_any_instance_of(Learning360::Client).to receive(:create_or_invite_user).with({
                                                                                               firstName: 'Remi',
                                                                                               job: nil,
                                                                                               lang: 'fr',
                                                                                               lastName: 'Gaillard',
                                                                                               mail: 'remigaillard@gmail.com',
                                                                                               organization: nil,
                                                                                               phone: nil,
                                                                                               sendCredentials: true
                                                                                             }).and_raise(Learning360::ApiResponseError.new('unavailableEmails'))
          allow_any_instance_of(Learning360::Client).to receive(:create_or_invite_user).with(
            {
              firstName: 'Remi',
              job: nil,
              lang: 'fr',
              lastName: 'Gaillard',
              mail: 'remigaillard#theaccount@gmail.com',
              organization: nil,
              phone: nil,
              sendCredentials: true
            }
          ).and_return(OpenStruct.new(_id: 'unique-lms-id-for-alias-spec'))
          described_class.call(user:)
          expect(user.reload.lms_email).to eq('davidgeismar+the-account@gmail.com')
          expect(user.reload.lms_email).to eq('unique-lms-id-for-alias-spec')
          expect(user.reload.lms_creation_status).to eq('user_created')
        end
      end

      context 'when lms call fails' do
        # TODO: how to fix that ?
        # it 'should not update lms_id nor lms_creation_status' do
        #   allow_any_instance_of(Learning360::Client).to receive(:create_or_invite_user).and_raise(Learning360::ApiResponseError.new('random mess'))
        #
        #   described_class.call(user:)
        #   expect(user.reload.lms_id).to eq(nil)
        #   expect(user.lms_creation_status).to eq(nil)
        # end
      end
    end
  end
end
