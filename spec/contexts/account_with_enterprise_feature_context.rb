require 'rails_helper'

RSpec.shared_context 'account_with_enterprise_feature_context', shared_context: :metadata do
  let(:lms_type) { 'three_sixty_learning' }
  let(:account) do
    create(
      :account,
      :with_global_config,
      :with_default_currency_eur,
      :with_default_language_fr,
      :with_shop,
      :with_app_style,
      :with_enterprise_features,
      lms_type:
    )
  end

  before do
    create_page('all', account)
    create_page('catalogue', account)
    create_page('thank_you', account)
    create_page('organization_new', account)
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end
end
