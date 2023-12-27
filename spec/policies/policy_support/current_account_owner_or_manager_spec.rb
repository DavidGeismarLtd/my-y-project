require 'rails_helper'

class DummyPolicy
  include PolicySupport
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end
end

RSpec.describe DummyPolicy do
  include_context 'policy spec setup'

  let(:record) { create(:yunoo_path, account:) }

  describe '#current_account_owner_or_manager?' do
    context 'when user is an account manager' do
      before do
        let(:user) { manager }
      end

      it 'returns true' do
        expect(policy.current_account_owner_or_manager?).to be true
      end
    end

    context 'when user is an account owner' do
      before do
        let(:user) { account_owner }
      end

      it 'returns true' do
        expect(policy.current_account_owner_or_manager?).to be true
      end
    end

    context 'when user is neither' do
      before do
        let(:user) { customer }
      end

      it 'returns false' do
        expect(policy.current_account_owner_or_manager?).to be false
      end
    end
  end
end
