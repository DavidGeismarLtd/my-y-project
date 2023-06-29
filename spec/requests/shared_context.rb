require 'rails_helper'

RSpec.shared_context 'requests_context', shared_context: :metadata do
  def set_session(vars = {})
    post 'http://subdomain.lvh.me:3000/test/session', params: { session_vars: vars }
    expect(response).to have_http_status(:created)

    # vars.each_key do |var|
    #   expect(session[var]).to be_present
    # end
  end

  let(:lms_type) { 'three_sixty_learning' }
  let!(:account) do
    create(
      :account,
      :with_global_config,
      :with_default_currency_eur, :with_default_language_fr,
      :with_en_language,
      :with_currency_usd,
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
