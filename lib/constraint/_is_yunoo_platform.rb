# frozen_string_literal: true

module Constraint
  # checkin if url is yunoo platform
  class IsYunooPlatform
    def matches?(request)
      request.domain == ENV['PLATFORM_DOMAIN'] && base_subdomain?(request.subdomain)
    end

    def base_subdomain?(subdomain)
      %w[www app].include?(subdomain) || subdomain.blank?
    end
  end
end
