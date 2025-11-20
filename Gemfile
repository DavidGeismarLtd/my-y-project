source 'https://rubygems.org'

ruby '~> 3.2.0'

gem 'rails', '~> 7.2.0'
gem 'wicked'
gem 'hotwire-rails'
gem 'sass-rails', '>= 6'
gem 'pg', '~> 1.4.5', '< 2.0'
gem 'puma', '~> 6'
gem 'webpacker', '~> 5.4.3'
gem 'tailwindcss-rails', '~> 2.0'
# potentially remove if unused
gem 'jbuilder'
gem 'rails-i18n'
gem 'redis'
gem 'mobility', '~> 1.2.9'
gem 'cloudinary', "~> 1.23.0"
gem 'mobility-ransack', '~> 1.2.1'
gem 'ransack', github: 'activerecord-hackery/ransack', branch: 'main'
gem 'devise', github: 'heartcombo/devise'
gem 'money-rails', '~> 1.15.0'
gem 'moodle_rb', git: 'https://github.com/DavidGeismarLtd/moodle-rb.git', branch: 'develop'
gem 'enumerize', "~> 2.5.0"
gem 'httparty', "~> 0.20.0"
gem 'sidekiq'
gem 'administrate_exportable', "~> 0.6.1"
gem 'eu_central_bank'
gem 'rise_up', git: 'https://github.com/DavidGeismarLtd/riseup.git', branch: 'master'
gem 'learning_360', git: 'https://github.com/DavidGeismarLtd/learning_360.git', branch: 'master'
gem 'canvas_instructure', git: 'https://github.com/DavidGeismarLtd/canvas-instructure.git', branch: 'master'
gem 'jwt', "~> 2.5.0"
gem 'rack-cors'
gem 'sentry-ruby'
gem 'sentry-rails'
gem "sentry-sidekiq"
gem 'fastimage', "~> 2.2.6"
gem 'wicked_pdf', "~> 2.6.3"
gem 'wkhtmltopdf-heroku', '3.0.0', group: :production
gem 'wkhtmltopdf-binary', "~> 0.12.6.6", group: [:development, :test]
gem 'sitemap_generator', "~> 6.3.0"
gem 'bootsnap', '~> 1.15.0', require: false
gem 'omniauth-google-oauth2', "~> 1.1.1"
gem 'omniauth-facebook', "~> 9.0.0"
gem 'omniauth-rails_csrf_protection', "~> 1.0.1"
gem 'administrate', '~> 0.20.0'
gem 'administrate-field-jsonb'
gem 'administrate-field-active_storage'
gem 'administrate-field-trix', "~> 0.0.3"
gem "administrate-field-mobility", "0.0.1"
gem 'devise_invitable', '~> 2.0.6'
gem 'devise_masquerade', "~> 2.0.3"
gem 'pundit', '~> 2.2.0'
gem 'stripe', "~> 8.0.0"
gem 'paystack', git: 'https://github.com/YunooEdTech/paystack.git', branch: 'master'
gem 'trix-rails', "~> 2.4.0", require: 'trix'
gem 'acts_as_tenant', "~> 0.5.3"
gem 'lockbox'
gem 'active_storage_validations', "~> 1.0.3"
gem 'countries', "~> 5.2.0"
gem 'friendly_id', '~> 5.4.2'
gem 'friendly_id-mobility', "~> 1.0.3"
gem 'sidekiq-failures', "~> 1.0.4"
gem 'view_component', "~> 2.78.0"
gem 'nokogiri', "~> 1.14.0" # >= 1.14.0 for Ruby 3.2+
gem 'pg_search'
gem 'kaminari'
gem 'image_processing', '~> 1.2'
gem 'store_model'
gem 'clearbit'
gem 'miro'
gem 'concurrent-ruby'
gem "ruby-openai"
gem "shutterstock-ruby"
gem 'country_select'
gem 'yt', '~> 0.32.0'
gem 'recaptcha', require: 'recaptcha/rails'
gem 'acts_as_list'
gem 'hubspot-api-client'







# gem 'maglevcms', path: '../../Maglev/maglev-core', require: false
# gem 'maglevcms', '~> 1.3.0', require: false
# gem 'maglevcms', path: '../../Maglev/maglev-core', require: false
# gem 'maglevcms', '~> 1.3.0', require: false
# gem 'maglevcms', branch: 'feat-translate-page-service', git: 'https://github.com/maglevhq/maglev-core.git', require: false
# # gem 'maglevcms-pro', path: '../../Maglev/maglev-pro', require: 'maglev/pro'
# gem 'maglevcms-pro', branch: 'feat-translate-page-service',
#                      git: "https://#{ENV['GITHUB_TOKEN']}:x-oauth-basic@github.com/maglevhq/maglev-pro.git",
#                      require: 'maglev/pro'
#  # gem 'maglevcms-cli', path: '../../Maglev/maglev-cli', group: :development
# gem 'maglevcms-cli', branch: 'master',
#                      git: "https://#{ENV['GITHUB_TOKEN']}:x-oauth-basic@github.com/maglevhq/maglev-cli.git",
#                      require: 'maglev/pro',
#                      group: :development


group :review do
  gem 'platform-api'
  gem 'dnsimple', '~> 6.0'
end

group :development, :test do
  gem 'database_cleaner-active_record', "~> 2.0.1"
  gem 'selenium-webdriver', '~> 4.14'
  gem 'dotenv-rails', "~> 2.8.1"
  gem 'pry-byebug', "~> 3.10.1"
  gem 'rspec-rails', '~> 7.1'
  gem 'annotate', "~> 3.2.0"
  gem 'letter_opener', "~> 1.8.1"
  gem 'active_record_query_trace', "~> 1.8"
  gem 'awesome_print'
end

gem 'parallel_tests', group: [:development, :test]
gem 'factory_bot_rails', "~> 6.4.0", group: [:development, :test]
gem 'ffaker', "~> 2.21.0", group: [:development, :test]


group :development do
  gem 'database_consistency', require: false
  gem 'rails-erd', "~> 1.7.2"
  gem 'listen', '~> 3.7.1'
  # might need to comment that to run tes in parallel
  # gem 'web-console', '~> 4.2.0'
  gem 'bullet', '~> 7.2.0'
  gem 'better_errors', '~> 2.9.1'
  gem 'binding_of_caller', "~> 1.0.0"
  gem 'rubocop', "~> 1.39.0"
  gem 'rubocop-rails', require: false
  gem 'rubocop-rake', require: false
  gem 'panolint', require: false
  gem 'rubocop-rspec', require: false
  # Use MaglevCLI to install Maglev PRO
end

group :test do
  gem 'simplecov', "~> 0.21.2"
  gem 'capybara', '~> 3.39', '>= 3.39.2'
  gem 'shoulda-matchers', '~> 4.5.1'
  gem 'timecop', '~> 0.9.6'
  gem 'rails-controller-testing', "~> 1.0.5"
end
