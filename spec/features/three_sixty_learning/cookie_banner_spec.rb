require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'basic_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'base_context')

RSpec.describe 'Cookie banner', type: :feature do
  include_context 'basic_account_context'
  include_context 'features_base_context'

  let(:lms_type) { 'three_sixty_learning' }
  before do
    create_page('catalogue', account)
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

  it 'sets all as yunoo_cookie_preferences when default accept is clicked ' do
    find("button[data-action='click->cookie-banner#acceptAll']").click
    check_cookie_value('all')
  end

  it 'sets necessary as yunoo_cookie_preferences when Non merci is clicked ' do
    page.driver.browser.manage.delete_all_cookies
    find("button[data-action='click->cookie-banner#refuseAll']").click
    check_cookie_value('necessary')
  end

  it 'sets custom cookie pref as yunoo_cookie_preferences when know more button is clicked ' do
    page.driver.browser.manage.delete_all_cookies
    find("button[data-action='click->cookie-banner#showCookieOptions']").click
    find("input[type='checkbox'][value='performance']").set(true)
    find("input[type='checkbox'][value='advertising']").set(true)
    find("button[data-action='click->cookie-banner#setCustomCookies']").click
    check_cookie_value('performance,advertising')
  end
end
