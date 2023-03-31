
# frozen_string_literal: true

# TODO: RUN AFTER STRIPE_PRODUCTS_DEPLOYMENT
namespace :cache do
  desc 'refresh cache'
  task delete_keys: :environment do
    Rails.cache.clear
  end
end
