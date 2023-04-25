require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'features', 'base_context')
require Rails.root.join('spec', 'contexts', 'account_with_enterprise_feature_context')

RSpec.shared_context 'signed_in_organization_owner_context', shared_context: :metadata do
  include_context 'features_base_context'
  include_context 'account_with_enterprise_feature_context'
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
