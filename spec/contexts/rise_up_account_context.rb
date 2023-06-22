require 'rails_helper'

RSpec.shared_context 'rise_up_account_context', shared_context: :metadata do
  let(:account) do
    create(
      :account,
      :rise_up,
      :with_global_config,
      :with_default_currency_eur,
      :with_default_language_fr,
      :with_shop,
      :with_app_style
    )
  end

  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end
end
