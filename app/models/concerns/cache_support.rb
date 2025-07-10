# frozen_string_literal: true

module CacheSupport
  extend ActiveSupport::Concern
  included do
    after_commit do
      Rails.cache.delete(self.class.default_cache_key)
    end
  end

  class_methods do
    def default_cache_key
      "#{to_s.underscore}_account_#{ActsAsTenant.current_tenant&.id}"
    end
  end
end
