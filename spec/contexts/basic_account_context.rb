require 'rails_helper'

RSpec.shared_context 'basic_account_context', shared_context: :metadata do
  let(:lms_type) { 'three_sixty_learning' }
  let(:account) do
    create(
      :account,
      :with_global_config,
      :with_shop,
      :with_app_style,
      lms_type:
    )
  end

  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end
end
