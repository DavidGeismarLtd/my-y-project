require 'rails_helper'

RSpec.shared_context 'basic_account_context', shared_context: :metadata do
  let(:account) do
    create(
      :account,
      :with_global_config,
      :with_shop,
      :with_app_style
    )
  end

  before do
    create_page('all', account)
    create_page('catalogue', account)
    create_page('thank_you', account)
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end
end
