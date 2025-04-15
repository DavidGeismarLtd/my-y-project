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

  describe '#current_account_manager?' do
    let(:record) { create(:yunoo_path, account:) }

    context 'when the user is a manager of the current tenant’s account' do
      let(:user) { manager }

      context 'and the record is a Class or Symbol' do
        let(:record) { :some_record } # or :some_symbol

        it 'returns true' do
          expect(policy.current_account_manager?).to be true
        end
      end

      context 'and the record is a yunoo_path associated with the current account' do
        it 'returns true' do
          expect(policy.current_account_manager?).to be true
        end
      end
    end
    # weird behavior with user that cant take other_account
    context 'when the user is a manager but not of the current tenant’s account' do
      let(:other_account) { create(:account, subdomain: 'testoe', name: 'testoe') }
      let(:user) do
        user = User.new(
          first_name: 'dav',
          last_name: 'id',
          account: other_account,
          type: 'Manager',
          username: "david"
        )
        user.save(validate: false)
        user
      end

      it 'returns false' do
        ActsAsTenant.without_tenant do
          expect(policy.current_account_manager?).to be false
        end
      end
    end

    context 'when the user is not a manager' do
      let(:user) { customer }

      it 'returns false' do
        expect(policy.current_account_manager?).to be false
      end
    end
  end
end
