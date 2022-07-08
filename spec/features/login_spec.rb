require 'rails_helper'

RSpec.feature 'login functionality' do
  let(:account) do
    create(
      :account,
      :with_app_style,
      :with_active_premium_plan,
      :with_en_language,
      :with_global_config_en,
      :with_shop,
      subdomain: 'test-product'
    )
  end
  before do
    create_page('all', account)
    create_page('catalogue', account)
    ActsAsTenant.current_tenant = account

    Capybara.app_host = 'http://test-product.lvh.me'
    ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
  end

  describe 'customer logging in' do
    let(:user) do
      create(
        :user,
        account: account,
        password: 'password123',
        password_confirmation: 'password123'
      )
    end

    scenario 'customer signs up' do
      visit new_user_session_path

      fill_in 'Email', with: user.email
      fill_in 'Password', with: 'password123'
      click_button 'Login'

      expect(current_path).to eq('/')
      expect(page).to have_content('Signed in successfully.')
    end
  end
end
