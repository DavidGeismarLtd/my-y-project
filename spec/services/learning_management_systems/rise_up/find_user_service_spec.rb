require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::FindUserService, :clean_db do
  include_context 'rise_up_account_context'

  describe '.call' do
    let(:user) { create(:user, :customer, email:, lms_email:, account:, lms_id:) }
    before do
      allow_any_instance_of(RiseUp::Client).to receive(:retrieve_users).and_return([
                                                                                     OpenStruct.new(id: 'lms-id')
                                                                                   ])
    end
    let(:subject) do
      described_class.call(user:)
    end

    context 'with lms_id' do
      let(:lms_id) { 'lms-id' }
      let(:email) { 'somerandom@email.com' }
      let(:lms_email) { nil }
      context 'without error' do
        before do
          allow_any_instance_of(RiseUp::Client).to receive(:get_user).and_return(OpenStruct.new(id: 'lms-id'))
        end
        it 'calls RiseUp get_user with lms_id', :clean_db do
          expect_any_instance_of(RiseUp::Client).to receive(:get_user).with('lms-id')
          subject
        end
        it 'returns a rise_up user', :clean_db do
          expect(subject.id).to eq('lms-id')
        end
      end

      context 'with not_found error' do
        before do
          allow_any_instance_of(RiseUp::Client).to receive(:get_user).and_raise(RiseUp::ApiResponseError, 'not_found')
        end
        it 'calls RiseUp get_user with lms_id', :clean_db do
          expect_any_instance_of(RiseUp::Client).to receive(:get_user).with('lms-id')
          subject
        end

        it 'returns nil', :clean_db do
          expect(subject).to eq(nil)
        end
      end
    end
  end
end
