Sidekiq.configure_server do |config|
  config.redis = { 
    url: "#{ENV['REDIS_URL']}/1",
    ssl_params: { verify_mode: OpenSSL::SSL::VERIFY_NONE },
    size: ENV['SIDEKIQ_CONCURRENCY'].to_i,
    network_timeout: 5, pool_timeout: 5
  }
end

Sidekiq.configure_client do |config|
  config.redis = { 
    url: "#{ENV['REDIS_URL']}/1",
    ssl_params: { verify_mode: OpenSSL::SSL::VERIFY_NONE },
    size: ENV['SIDEKIQ_CONCURRENCY'].to_i,
    network_timeout: 5, pool_timeout: 5
   }
end