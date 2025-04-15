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

  describe '#current_account_owner?' do
    let(:record) { create(:yunoo_path, account:) }

    context 'when the user is an account owner of the current tenant’s account' do
      let(:user) { account_owner }

      context 'and the record is a Class or Symbol' do
        let(:record) { Class.new } # or :some_symbol

        it 'returns true' do
          expect(policy.current_account_owner?).to be true
        end
      end

      context 'and the record is a yunoo_path associated with the current account' do
        it 'returns true' do
          expect(policy.current_account_owner?).to be true
        end
      end
    end

    context 'when the user is an account owner but not of the current tenants account' do
      let(:other_account) { create(:account, subdomain: 'random', name: 'ran') }
      let(:user) do
        user = User.new(
          first_name: 'dav',
          last_name: 'id',
          account: other_account,
          type: 'AccountOwner',
          username: "david"
        )
        user.save(validate: false)
        user
      end

      it 'returns false' do
        ActsAsTenant.without_tenant do
          expect(policy.current_account_owner?).to be false
        end
      end
    end

    context 'when the user is not an account owner' do
      let(:user) { customer }

      it 'returns false' do
        expect(policy.current_account_owner?).to be false
      end
    end
  end
end
