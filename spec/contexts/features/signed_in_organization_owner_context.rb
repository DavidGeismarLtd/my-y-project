require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'features', 'base_context')
require Rails.root.join('spec', 'contexts', 'account_with_enterprise_feature_context')

RSpec.shared_context 'signed_in_organization_owner_context', shared_context: :metadata do
  include_context 'features_base_context'
  include_context 'account_with_enterprise_feature_context'
  let!(:organization) do
    create(:organization, :with_billing_detail, :with_organization_owner, account:)
  end
  before do
    sign_in organization.organization_owner
  end
end
