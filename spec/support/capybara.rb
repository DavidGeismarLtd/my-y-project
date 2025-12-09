require 'capybara/rails'

Capybara.default_max_wait_time = 10

Capybara.register_driver :selenium_chrome_headless do |app|
  Capybara::Selenium::Driver.load_selenium
  browser_options = ::Selenium::WebDriver::Chrome::Options.new.tap do |opts|
    opts.args << '--headless=new' # comment to see the browser
    opts.args << '--window-size=1280,800'
    opts.args << '--disable-gpu' if Gem.win_platform?
    opts.args << '--disable-site-isolation-trials'
    opts.args << '--no-sandbox'
    opts.args << '--disable-dev-shm-usage'
  end
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: browser_options)
end

# NOTE: This essentially means that we are running all the tests on chromedriver.
Capybara.default_driver = :selenium_chrome_headless
Capybara.javascript_driver = :selenium_chrome_headless

Capybara.configure do |config|
  config.always_include_port = true
end

