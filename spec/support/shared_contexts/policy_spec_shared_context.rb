RSpec.shared_context 'policy spec setup', shared_context: :metadata do
  let(:account) { create(:account) }
  let(:customer) { create(:user, :customer, account:) }
  let(:organization_owner) { create(:user, :organization_owner, account:, organization:) }
  let(:account_owner) { create(:user, :account_owner, account:) }
  let(:collaborator) { create(:user, :collaborator, account:) }
  let(:manager) { create(:user, :manager, account:) }
  let(:admin) { [manager, account_owner].sample }
  let(:policy) { DummyPolicy.new(user, record) }

  before do
    ActsAsTenant.current_tenant = account
  end

  after do
    ActsAsTenant.current_tenant = nil
  end
end
