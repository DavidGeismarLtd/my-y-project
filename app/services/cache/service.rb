# require 'rainbow/refinement'

# using Rainbow

module Cache
  class Service
    include Singleton

    def build_cache_key(account_id, *params)
      key = "data/accounts/#{account_id}/#{I18n.locale}/#{params.join('/')}"
      # puts "Building KEY `#{key}`"
      key
    end

    def fetch(key, options = nil)
      # puts "Fetching KEY `#{key}`" # .green
      Rails.cache.fetch(key, options) do
        # puts "Building cache for KEY `#{key}`" # .green
        yield if block_given?
      end
    end

    def clear
      Rails.cache.clear
      puts 'Cache cleared' # .green
    end

    def delete(keys)
      if keys.is_a? String
        Rails.cache.delete keys
      elsif keys.is_a? Array
        Rails.cache.delete_multi keys
      else
        throw new Exception 'Argument must be an instance of String or Array'
      end
    end

    def cached_keys
      Rails.cache.redis.keys('*') || []
    end
  end
end
