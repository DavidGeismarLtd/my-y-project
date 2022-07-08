require 'rails_helper'

RSpec.feature 'sign up functionality' do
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

  scenario 'customer signs up' do
    visit new_user_registration_path

    fill_in 'First name', with: 'John'
    fill_in 'Last name', with: 'Wick'
    fill_in 'Email', with: 'john@wick.com'
    fill_in 'Password', with: 'password123'
    click_button 'Create my account'

    expect(current_path).to eq('/')
    expect(page).to have_content('Welcome! You have signed up successfully.')
  end
end
