require 'rails_helper'

RSpec.shared_context 'features_context', shared_context: :metadata do
  let(:account) do
    create(:account, :with_global_config, :with_shop, :with_app_style)
  end

  before do
    I18n.locale = :fr
    create_page('all', account)
    create_page('catalogue', account)
    create_page('thank_you', account)
    ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
    Capybara.app_host = 'http://subdomain.lvh.me'
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end
end
