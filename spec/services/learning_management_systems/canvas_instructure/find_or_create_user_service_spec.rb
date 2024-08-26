require 'rails_helper'

RSpec.describe LearningManagementSystems::CanvasInstructure::FindOrCreateUserService, type: :service, skip: 'skip' do
  pending 'pending tests'
  let(:user) { double('User', account:) }
  let(:account) { double('Account') }
  subject { described_class.new(user:) }

  describe '#initialize' do
    it 'initializes with user and account' do
      expect(subject.user).to eq(user)
      expect(subject.account).to eq(account)
    end
  end

  describe '#call' do
    context 'when user is found on canvas_instructure' do
      before do
        allow(FindUserService).to receive(:call).with(user:).and_return(user)
      end

      it 'returns the found user' do
        expect(subject.call).to eq(user)
      end
    end

    context 'when user is not found on canvas_instructure' do
      before do
        allow(FindUserService).to receive(:call).with(user:).and_return(nil)
        allow(CreateUserService).to receive(:call).with(user:).and_return(user)
      end

      it 'creates a new user' do
        expect(subject.call).to eq(user)
      end
    end
  end
end
