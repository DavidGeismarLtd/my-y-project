Sidekiq.configure_server do |config|
  config.redis = { 
    url: "#{ENV['REDIS_URL']}/1",
    ssl_params: { verify_mode: OpenSSL::SSL::VERIFY_NONE },
    size: ENV['SIDEKIQ_CONCURRENCY'].to_i,
    timeout: 5, 
    connect_timeout: 10, 
    reconnect_attempts: [
      0, # retry immediately
      0.25, # retry a second time after 250ms
      1, # retry a third and final time after another 1s
    ]
  }
end

Sidekiq.configure_client do |config|
  config.redis = { 
    url: "#{ENV['REDIS_URL']}/1",
    ssl_params: { verify_mode: OpenSSL::SSL::VERIFY_NONE },
    size: ENV['SIDEKIQ_CONCURRENCY'].to_i,
    timeout: 5, 
    connect_timeout: 10, 
    reconnect_attempts: [
      0, # retry immediately
      0.25, # retry a second time after 250ms
      1, # retry a third and final time after another 1s
    ]
   }
end