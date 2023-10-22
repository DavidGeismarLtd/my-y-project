# frozen_string_literal: true

module Constraint
  # checkin if url is yunoo platform
  class IsYunooPlatform
    def matches?(request)
      accepted_domains.include?(request.domain) && base_subdomain?(request.subdomain)
    end

    def base_subdomain?(subdomain)
      accepted_subdomains.include?(subdomain) || subdomain.blank?
    end

    def accepted_subdomains
      if Rails.env.development?
        %w[www app yunoo.eu]
      else
        %w[www app]
      end
    end

    def accepted_domains
      if Rails.env.development?
        [ENV.fetch('PLATFORM_DOMAIN', nil), 'ngrok.io']
      elsif Rails.env.staging?
        [ENV.fetch('PLATFORM_DOMAIN', nil), 'yunoo-staging.com']
      elsif Rails.env.preview?
        [ENV.fetch('PLATFORM_DOMAIN', nil), 'yunoo-review-apps.shop']
      else
        [ENV.fetch('PLATFORM_DOMAIN', nil), 'yunoo.io']
      end
    end
  end
end
