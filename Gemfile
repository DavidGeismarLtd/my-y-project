source 'https://rubygems.org'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '2.7.3'
gem 'easy_translate'
# Bundle edge Rails instead: gem 'rails', github: 'rails/rails'
gem 'rails', '6.1.4.1'
# Use postgresql as the database for Active Record
gem 'pg', '>= 0.18', '< 2.0'
# Use Puma as the app server
gem 'puma', '~> 5.0'
# Use SCSS for stylesheets
gem 'sass-rails', '>= 6'
# Transpile app-like JavaScript. Read more: https://github.com/rails/webpacker
gem 'webpacker', '~> 5.0'
# Turbolinks makes navigating your web application faster. Read more: https://github.com/turbolinks/turbolinks
gem 'turbolinks', '~> 5'
# Build JSON APIs with ease. Read more: https://github.com/rails/jbuilder
gem 'jbuilder', '~> 2.7'

gem 'rails-i18n', '~> 7.0.0'

gem 'redis'

gem 'mobility', '~> 1.2.5'

gem 'cloudinary'
# Use Active Model has_secure_password
# gem 'bcrypt', '~> 3.1.7'
gem 'devise', github: 'heartcombo/devise'

gem 'money-rails', '~>1.12'

gem 'enumerize'

gem 'httparty'

gem 'draper'

gem 'sidekiq'

gem 'learning_360', git: 'git://github.com/DavidGeismarLtd/learning_360.git', branch: 'master'

gem 'jwt'

gem 'sentry-rails'

gem 'fastimage'

gem 'administrate-field-jsonb'

gem 'wicked_pdf'

gem 'wkhtmltopdf-binary'
gem 'sitemap_generator'

# Use Active Storage variant
# gem 'image_processing', '~> 1.2'
# Reduces boot times through caching; required in config/boot.rb
gem 'bootsnap', '>= 1.4.2', require: false

gem 'omniauth-google-oauth2'
gem 'omniauth-facebook'
gem 'omniauth-rails_csrf_protection'

gem 'acts_as_list', '~> 1.0'
gem 'administrate'
gem 'administrate-field-active_storage'
gem 'administrate-field-trix'
gem 'devise_invitable', '~> 2.0.0'
gem 'devise_masquerade'
gem 'faker', git: 'https://github.com/faker-ruby/faker.git', branch: 'master'
gem 'image_processing'
gem 'pundit', '~> 2.1'
gem 'stripe'
gem 'trix-rails', require: 'trix'
gem 'gocardless_pro'
gem 'acts_as_tenant'
gem 'lockbox'
gem 'active_storage_validations'
gem 'countries'
gem 'friendly_id', '~> 5.4.0'
gem 'sidekiq-failures'

group :development, :test do
  # Call 'byebug' anywhere in the code to stop execution and get a debugger console
  gem 'database_cleaner-active_record'
  gem 'dotenv-rails'
  gem 'factory_bot'
  gem 'pry-byebug'
  gem 'rspec-rails'
  gem 'selenium-webdriver'
  gem 'annotate'
  gem 'letter_opener'
  gem 'active_record_query_trace'
end

group :development do
  # Access an interactive console on exception pages or by calling 'console' anywhere in the code.
  gem 'listen', '~> 3.2'
  gem 'web-console', '>= 3.3.0'
  gem 'bullet'
  # Spring speeds up development by keeping your application running in the background. Read more: https://github.com/rails/spring
  gem 'better_errors', '~> 2.7'
  gem 'binding_of_caller'
  gem 'rubocop'
  gem 'spring'
  gem 'spring-watcher-listen', '~> 2.0.0'
end

group :test do
  gem 'capybara'
  gem 'shoulda-matchers', '~> 4.0'
  gem 'timecop', '~> 0.9.2'
  gem 'vcr'
  gem 'webdrivers', '~> 4.0', require: false
  gem 'webmock'
  gem 'rails-controller-testing'
end

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'tzinfo-data', platforms: %i[mingw mswin x64_mingw jruby]
