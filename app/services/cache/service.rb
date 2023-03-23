module Cache
  class Service
    include Singleton

    def build_cache_key(account_id, *params)
      "#{account_id}__#{I18n.locale}__#{params.join('__')}"
    end

    def fetch(key, options = nil)
      cache_keys = Rails.cache.fetch(:yunoo_cache_keys) || []
      cache_keys.push(key) unless cache_keys.include?(key)
      cached_data = Rails.cache.fetch(key, options) do
        yield if block_given?
      end
      Rails.cache.write(:yunoo_cache_keys, cache_keys, expires_in: 12.hours)
      cached_data
    end

    def views_cache_keys
      Rails.cache.redis.keys('views*')
    end

    def clear
      Rails.cache.clear
    end

    def drop_key
      Rails.cache.clear
    end

    def cached_keys
      Rails.cache.fetch(:yunoo_cache_keys) || []
    end
  end
end
