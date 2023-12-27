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

  describe '#current_account_owner_or_manager_has_access_to?' do
    let(:method) { :some_method }
    let(:record) { create(:yunoo_path, account:) }

    context 'when the user is an account owner' do
      let(:user) { account_owner }
      it 'returns true' do
        expect(policy.current_account_owner_or_manager_has_access_to?(method)).to be true
      end
    end

    context 'when the user is an account manager' do
      let(:user) { manager }

      context 'and has ACL for the requested resource and method' do
        before do
          allow(user).to receive(:has_acl_for).with('dummy', method).and_return(true)
        end

        it 'returns true' do
          expect(policy.current_account_owner_or_manager_has_access_to?(method)).to be true
        end
      end

      context 'and does not have ACL for the requested resource and method' do
        before do
          allow(user).to receive(:has_acl_for).with('dummy', method).and_return(false)
        end

        it 'returns false' do
          expect(policy.current_account_owner_or_manager_has_access_to?(method)).to be false
        end
      end
    end

    context 'when the user is neither an account owner nor a manager' do
      let(:user) { customer }

      it 'returns false' do
        expect(policy.current_account_owner_or_manager_has_access_to?(method)).to be false
      end
    end
  end
end
