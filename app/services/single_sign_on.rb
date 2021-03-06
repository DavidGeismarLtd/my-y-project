# frozen_string_literal: true

module SingleSignOn
  # generates the sso redirect url
  class RedirectService
    def self.redirect_url(resource)
      new(resource).url
    end

    def url
      "#{ENV['LMS_BASE_URL']}search/learningItems?company=#{ENV['LEARNING_COMPANY_ID']}&jwt=#{token}"
    end

    private

    attr_accessor :resource

    def initialize(resource)
      self.resource = resource
    end

    def token
      exp = Time.now.to_i + 4 * 3600
      payload = {
        # compusory fields
        iat: DateTime.now.to_i,
        jti: resource.id,
        email: resource.email,
        expiresIn: exp
      }
      JWT.encode payload, ENV['SSO_SECRET'], 'HS256', { typ: 'JWT' }
    end
  end
end
