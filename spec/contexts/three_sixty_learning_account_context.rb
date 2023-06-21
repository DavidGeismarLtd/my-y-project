require 'rails_helper'

RSpec.shared_context 'three_sixty_learning_account_context', shared_context: :metadata do
  let(:account) do
    create(
      :account,
      :three_sixty_learning,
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
