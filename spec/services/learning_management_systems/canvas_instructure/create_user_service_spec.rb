require 'rails_helper'

RSpec.describe LearningManagementSystems::CanvasInstructure::CreateUserService, type: :service, skip: 'skip' do
  pending 'pending tests'
  let(:user) { double('User', account:, email: 'test@example.com') }
  let(:account) { double('Account', lms_client:) }
  let(:lms_client) { double('LmsClient') }
  let(:lms_user) { double('LmsUser', id: '123') }
  subject { described_class.new(user:) }

  before do
    allow(lms_client).to receive(:create_user).and_return(lms_user)
  end

  describe '#initialize' do
    it 'initializes with user and account' do
      expect(subject.user).to eq(user)
      expect(subject.account).to eq(account)
    end
  end

  describe '#call' do
    it 'updates the user with LMS data' do
      expect(user).to receive(:update).with(
        lms_data: lms_user,
        lms_id: '123',
        lms_email: 'test@example.com',
        lms_creation_status: 'user_created'
      )
      subject.call
    end
  end
end
