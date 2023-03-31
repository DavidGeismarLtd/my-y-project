Sidekiq.configure_server do |config|
  db = 0
  case ENV['RAILS_ENV']
  when 'production'
    db = 3
  when 'staging'
    db = 2
  when 'test'
    db = 1
  when 'development'
  else
    db = 0
  end
  config.redis = { url: "#{ENV['REDIS_URL']}/#{db}" }
end