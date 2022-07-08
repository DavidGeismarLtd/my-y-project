require 'rails_helper'
RSpec.describe 'Cookie banner', type: :feature do
  let(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_fr_language,
      :with_app_style,
      :with_shop,
      subdomain: 'test-program'
    )
  end
  before do
    ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
    Capybara.app_host = 'http://test-program.lvh.me'
    create_page('catalogue', account)
    create_page('all', account)
    visit '/'
    page.driver.browser.manage.delete_all_cookies
  end

  def check_cookie_value(cookie_expectation)
    yunoo_cookie_preferences = Capybara.current_session.driver.browser.manage.all_cookies.first[:value]
    expect(yunoo_cookie_preferences).to eq(cookie_expectation)
  end
  it 'displays the cookie banner if yunoo_cookie_preferences isnt set' do
    expect(page).to have_content('En continuant à naviguer sur ce site, vous acceptez l’utilisation de cookies')
  end

  it 'doesnt display the cookie banner if yunoo_cookie_preferences is set' do
    page.driver.browser.manage.add_cookie(name: '_yunoo-cookie-preferences', value: 'all')
    visit '/'
    expect(page).to have_no_content('Nos partenaires et nous déposons des cookies et utilisons des informations non sensibles')
  end

  it 'sets necessary as yunoo_cookie_preferences when default accept is clicked ' do
    find('#accept-all-cookies').click
    check_cookie_value('all')
  end

  it 'sets necessary as yunoo_cookie_preferences when Non merci is clicked ' do
    page.driver.browser.manage.delete_all_cookies
    find('#no-cookie').click
    check_cookie_value('necessary')
  end

  it 'sets custom cookie pref as yunoo_cookie_preferences when know more button is clicked ' do
    page.driver.browser.manage.delete_all_cookies
    find('#cookie-know-more-btn').click
    find("input[type='checkbox'][value='performance']").set(true)
    find("input[type='checkbox'][value='advertising']").set(true)
    find('#set-custom-cookies').click
    check_cookie_value('performance,advertising')
  end
end
