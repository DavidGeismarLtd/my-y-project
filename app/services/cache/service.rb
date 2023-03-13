module Cache
  class Service
    include Singleton

    def build_cache_key(domain, subdomain, *params)
      "#{domain}__#{subdomain}__#{I18n.locale}__#{params.join('__')}"
    end

    def clear
      Rails.cache.clear
    end
  end
end
