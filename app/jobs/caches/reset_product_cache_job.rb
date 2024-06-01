module Caches
  class ResetProductCacheJob < ApplicationJob
    queue_as :default

    def perform(product_id, account_id)
      Rails.cache.delete_matched("*products/#{product_id}*")
      Rails.cache.delete_matched("*product_id=#{product_id}/*")
      Rails.cache.delete_matched("*accounts/#{account_id}*filter_product*")
    end
  end
end
