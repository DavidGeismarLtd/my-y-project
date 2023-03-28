require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'features', 'with_pages_context')

RSpec.shared_context 'features_base_context', shared_context: :metadata do
  include_context 'with_pages_context'
  before do
    I18n.locale = :fr
    ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
    Capybara.app_host = 'http://subdomain.lvh.me'
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end
end
