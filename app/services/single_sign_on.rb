# frozen_string_literal: true

module SingleSignOn
  class UnprocessableRessource < RuntimeError; end
  # generates the sso redirect url

  class RedirectService
    LMS_BASE_URL = 'https://zedental.360learning.com/'
    def self.redirect_url(resource, origin)
      new(resource, origin).url
    end

    def url
      ssoable?
      "#{LMS_BASE_URL}?company=#{ENV['LEARNING_COMPANY_ID']}&jwt=#{token}"
    end

    private

    attr_accessor :resource, :origin

    def initialize(resource, origin)
      self.resource = resource
      self.origin = origin
    end

    def ssoable?
      ssoable_user? && from_ssoable_origin?
    end

    def ssoable_user?
      unless resource.registrations.present? || resource.admin
        raise UnprocessableRessource, 'bad user'
      end
    end

    def from_ssoable_origin?
      raise UnprocessableRessource, 'bad origin' if origin != LMS_BASE_URL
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
