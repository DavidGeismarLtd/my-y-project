
# frozen_string_literal: true

# TODO: RUN AFTER STRIPE_PRODUCTS_DEPLOYMENT
namespace :cache do
  desc 'refresh cache'
  task delete_keys: :environment do
    redis = Rails.cache.redis
    keys_to_delete = redis.keys("views*") + redis.keys("data/accounts*")
    redis.del(keys_to_delete)
  end
end
