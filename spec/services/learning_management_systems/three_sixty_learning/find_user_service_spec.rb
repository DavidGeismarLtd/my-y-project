require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::FindUserService do
  describe '.call' do
    let(:account) do
      create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr,
             lms_type: 'three_sixty_learning')
    end
    let(:user) { create(:user, :customer, email:, lms_email:, account:, lms_id: nil) }
    before do
      allow_any_instance_of(Learning360::Client).to receive(:get_user).and_return(OpenStruct.new(_id: 'lms-id'))
    end
    let(:subject) do
      # weird but necessary
      user.account.reload
      described_class.call(user:)
    end

    context 'with email and without lms_email' do
      let(:email) { 'remigaillard@gmail.com' }
      let(:lms_email) { nil }
      it 'should update the lms_email' do
        expect { subject }.to change(user, :lms_email).from(nil).to('remigaillard@gmail.com')
      end
    end

    context 'with lms_email' do
      let(:email) { 'remigaillard@gmail.com' }
      let(:lms_email) { 'remigaillard@gmail.com' }
      it 'shoul call the 360 api and update the user lms_id' do
        expect { subject }.to change(user, :lms_id).from(nil).to('lms-id')
      end
    end
  end
end
