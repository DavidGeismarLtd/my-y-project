$redis = Redis.new(
  url: ENV['REDIS_URL'] || 'redis://localhost:6379/0', 
  ssl_params: { verify_mode: OpenSSL::SSL::VERIFY_NONE }, 
  timeout: 5, 
  connect_timeout: 10, 
  reconnect_attempts: [
    0, # retry immediately
    0.25, # retry a second time after 250ms
    1, # retry a third and final time after another 1s
  ]
)