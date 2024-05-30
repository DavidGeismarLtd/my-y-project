require 'rails_helper'

RSpec.shared_context 'rise_up_account_context', shared_context: :metadata do
  let(:account) do
    create(
      :account,
      :rise_up,
      :with_default_currency_eur,
      :with_default_language_fr,
      :with_en_language,
      :with_shop,
      :with_app_style
    )
  end

  let!(:global_config) do
    create(:global_config, :rise_up, account:)
  end

  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    allow_any_instance_of(RiseUp::Client).to receive(:authenticate).and_return(true)
  end
end
