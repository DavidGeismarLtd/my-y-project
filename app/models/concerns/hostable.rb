module Hostable
  extend ActiveSupport::Concern

  def full_domain_with_protocol
    "https://#{full_domain}"
  end

  def full_domain
    "#{subdomain}.#{domain}"
  end

  def app_host
    "#{full_domain}#{app_port}"
  end

  def app_port
    Rails.env.development? ? ':3000' : nil
  end
end
