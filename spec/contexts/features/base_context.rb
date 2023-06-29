require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'features', 'with_pages_context')

RSpec.shared_context 'features_base_context', shared_context: :metadata do
  include_context 'with_pages_context'

  def set_session(vars = {})
    post 'http://subdomain.lvh.me:3000/test/session', params: { session_vars: vars }
    expect(response).to have_http_status(:created)

    # vars.each_key do |var|
    #   expect(session[var]).to be_present
    # end
  end

  before do
    I18n.locale = :fr
    ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
    Capybara.app_host = 'http://subdomain.lvh.me'
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end
end
