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

  describe '#user_admin_with_access_or_owns_organization?' do
    let(:record) { create(:billing_detail, account:, organization:) }
    let(:method) { :some_method }
    let(:organization) { create(:organization, account:) }

    before do
      allow(record).to receive(:organization_id).and_return(organization.id)
    end

    context 'when the user owns the organization' do
      let(:user) { create(:user, :organization_owner, organization:, account:) }

      it 'returns true' do
        expect(policy.user_admin_with_access_or_owns_organization?(method)).to be true
      end
    end

    context 'when the user is an account owner' do
      let(:user) { account_owner }

      before do
        allow(policy).to receive(:current_account_owner_or_manager_has_access_to?).and_return(true)
      end

      it 'returns true' do
        expect(policy.user_admin_with_access_or_owns_organization?(method)).to be true
      end
    end

    context 'when the user is an account manager with access' do
      let(:user) { manager }

      before do
        allow(user).to receive(:has_acl_for).with('dummy', method).and_return(true)
      end

      it 'returns true' do
        expect(policy.user_admin_with_access_or_owns_organization?(method)).to be true
      end
    end

    context 'when the user is neither an owner of the organization nor has admin access' do
      let(:user) { customer }

      before do
        allow(policy).to receive(:current_account_owner_or_manager_has_access_to?).and_return(false)
        allow(user).to receive(:organization_id).and_return(nil)
      end

      it 'returns false' do
        expect(policy.user_admin_with_access_or_owns_organization?(method)).to be false
      end
    end
  end
end
