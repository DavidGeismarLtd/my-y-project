require 'rails_helper'

RSpec.shared_context 'signed_in_organization_owner_context', shared_context: :metadata do
  let!(:organization_owner) do
    create(:user, :organization_owner, account:)
  end
  let!(:organization) do
    create(:organization, organization_owner_id: organization_owner.id, account:)
  end
  before do
    sign_in organization_owner
  end
end
