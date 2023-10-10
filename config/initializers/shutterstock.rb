ShutterstockRuby.configure do |config|
  config.api_client = ENV.fetch('SHUTTERSTOCK_API_CLIENT', nil)
  config.api_secret = ENV.fetch('SHUTTERSTOCK_API_SECRET', nil)
end