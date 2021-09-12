module DomainIdentification
  extend ActiveSupport::Concern

  def subdomain
    request.subdomain.present? ? request.subdomain : nil
  end

  def domain
    request.domain
  end

  def base_app(request)
    platform_subdomain?(request) &&
      platform_domain?(request)
  end

  def platform_domain?(request)
    if Rails.env.development?
      request.domain == ENV['PLATFORM_DOMAIN'] ||
        request.domain == 'ngrok.io'
    else
      request.domain == ENV['PLATFORM_DOMAIN']
    end
  end

  def platform_subdomain?(request)
    ENV['PLATFORM_SUBDOMAINS']
      .split(',')
      .include?(request.subdomain)
  end

  def lms_test_account?
    current_tenant.subdomain == 'demo' &&
      current_tenant.domain == 'yunoo.io'
  end
end
