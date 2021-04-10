# frozen_string_literal: true

module SingleSignOn
  # generates the sso redirect url
  class RedirectService
    def self.redirect_url(user)
      new(user).url
    end

    def url
      "#{ENV['LMS_BASE_URL']}search/learningItems?company=#{lms_company_id}&jwt=#{token}"
    end

    private

    attr_accessor :user

    def initialize(user)
      self.user = user
    end

    def lms_company_id
      user.account.global_config.learning_company_id
    end

    def sso_secret
      user.account.global_config.learning_sso_secret
    end

    def token
      exp = Time.now.to_i + 4 * 3600
      payload = {
        # compusory fields
        iat: DateTime.now.to_i,
        jti: user.id,
        email: user.email,
        expiresIn: exp
      }
      JWT.encode payload, sso_secret, 'HS256', { typ: 'JWT' }
    end
  end
end
