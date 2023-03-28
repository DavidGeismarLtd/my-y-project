require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::CreateUserService do
  let(:account) do
    create(:account, :rise_up, name: 'the-account')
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
    context 'when email is available' do
      it 'should update the user with the lms_id and the response status' do
        allow_any_instance_of(RiseUp::Client).to receive(:create_user).and_return(OpenStruct.new(
                                                                                    email: 'remigaillard@gmail.com',
                                                                                    id: 'unique-lms-id-for-alias-spec'
                                                                                  ))
        described_class.call(user:)
        expect(user.reload.lms_email).to eq('remigaillard@gmail.com')
        expect(user.reload.lms_id).to eq('unique-lms-id-for-alias-spec')
        expect(user.reload.lms_creation_status).to eq('user_created')
      end
    end

    context 'when lms call fails' do
      # TODO: how to fix that ?
      # it 'should not update lms_id nor lms_creation_status' do
      #   allow_any_instance_of(RiseUp::Client).to receive(:create_user).and_raise(RiseUp::ApiResponseError.new('random mess'))
      #
      #   described_class.call(user:)
      #   expect(user.reload.lms_id).to eq(nil)
      #   expect(user.lms_creation_status).to eq(nil)
      # end
    end
  end
end
