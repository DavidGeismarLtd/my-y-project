require 'rails_helper'

RSpec.shared_context 'features_base_context', shared_context: :metadata do
  before do
    I18n.locale = :fr
    ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
    Capybara.app_host = 'http://subdomain.lvh.me'
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end
end
