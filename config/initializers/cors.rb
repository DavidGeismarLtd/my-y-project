Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins  "*.riseup.ai"
    resource '*',
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head],
      credentials: true
  end
end