# config/initializers/recaptcha.rb
Recaptcha.configure do |config|
  config.site_key  = ENV.fetch('RECAPTCHA_SITE_KEY')
  config.secret_key = ENV.fetch('RECAPTCHA_SECRET_KEY')
  # If you use a proxy: config.proxy = 'http://...'
  # # https://www.google.com/u/5/recaptcha/admin/site/514378197
end
