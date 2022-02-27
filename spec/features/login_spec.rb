require 'rails_helper'

RSpec.feature 'login functionality' do
  let(:account) do
    create(
      :account,
      :with_app_style,
      :with_active_premium_plan,
      :with_global_config_en,
      :with_shop,
      subdomain: 'test-program'
    )
  end
  before do
    create_page('all', account)
    create_page('catalogue', account)
    ActsAsTenant.current_tenant = account

    Capybara.app_host = 'http://test-program.lvh.me'
    ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
  end

  describe 'customer logging in' do
    let(:user) { create(:user, account: account, password: 'password123', password_confirmation: 'password123') }

    scenario 'customer signs up' do
      visit new_user_session_path

      fill_in 'Email', with: user.email
      fill_in 'Password', with: 'password123'
      click_button 'Login'

      expect(current_path).to eq('/')
      expect(page).to have_content('Signed in successfully.')
    end
  end

  describe 'admin loggin in', wip: true do
    let(:admin) do
      admin = Manager.new(
        email: "admin@#{account.subdomain}.com",
        password: 'password',
        password_confirmation: 'password',
        account_id: account.id
      )
      admin.skip_confirmation!
      admin.save
      admin
    end

    scenario 'admin logs in' do
      visit new_user_session_path

      fill_in 'Email', with: admin.email
      fill_in 'Password', with: 'password'
      click_button 'Login'

      expect(current_path).to eq('/admin')
      expect(page).to have_content('Signed in successfully.')
    end
  end
end
