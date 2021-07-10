require 'rails_helper'

RSpec.describe 'Visit contact page', type: :feature do
  context 'when I visit the contact page' do
    let!(:account) do
      create(
        :account,
        :with_active_premium_plan,
        :with_global_config,
        :with_app_style,
        :with_shop,
        subdomain: 'test-program'
      )
    end

    before do
      create_page('contact', account)
      ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
      Capybara.app_host = 'http://test-program.lvh.me'
    end
    it 'displays a contact form' do
      pending 'account with website not supported anymore'
      visit '/contact'
      expect(page).to have_content 'Formulaire de contact'
    end
  end
end
