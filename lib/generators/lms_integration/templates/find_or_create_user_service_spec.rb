require 'rails_helper'

RSpec.describe LearningManagementSystems::<%= @lms_name.camelize %>::FindOrCreateUserService, type: :service do
  let(:user) { double('User', account: account) }
  let(:account) { double('Account') }
  subject { described_class.new(user: user) }

  describe '#initialize' do
    it 'initializes with user and account' do
      expect(subject.user).to eq(user)
      expect(subject.account).to eq(account)
    end
  end

  describe '#call' do
    context 'when user is found on <%= @lms_name %>' do
      before do
        allow(FindUserService).to receive(:call).with(user: user).and_return(user)
      end

      it 'returns the found user' do
        expect(subject.call).to eq(user)
      end
    end

    context 'when user is not found on <%= @lms_name %>' do
      before do
        allow(FindUserService).to receive(:call).with(user: user).and_return(nil)
        allow(CreateUserService).to receive(:call).with(user: user).and_return(user)
      end

      it 'creates a new user' do
        expect(subject.call).to eq(user)
      end
    end
  end
end
