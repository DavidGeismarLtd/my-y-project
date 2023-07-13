require 'rails_helper'

RSpec.shared_context 'requests_context', shared_context: :metadata do
  let(:lms_type) { 'three_sixty_learning' }
  let!(:account) do
    create(
      :account,
      :with_global_config,
      :with_default_currency_eur, :with_default_language_fr, :with_en_language,
      :with_shop,
      :with_app_style,
      lms_type:
    )
  end

  before do
    I18n.locale = :fr
    create_page('all', account)
    create_page('catalogue', account)
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end
end
