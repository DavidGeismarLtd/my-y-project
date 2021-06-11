# frozen_string_literal: true

module SingleSignOn
  # generates the sso redirect url
  class RedirectService
    def self.redirect_url(user)
      new(user).url
    end

    def url
      "#{lms_base_url}search/learningItems?&learningitem=programSessions&learningitem=paths&sortOrder=mostRecent&company=#{lms_company_id}&jwt=#{token}"
    end

    private

    attr_accessor :user

    def initialize(user)
      self.user = user
    end

    def lms_base_url
      global_config.lms_base_url
    end

    def lms_company_id
      global_config.learning_company_id
    end

    def sso_secret
      global_config.learning_sso_secret
    end

    def global_config
      @global_config ||= user.account.global_config
    end

    def token
      exp = Time.now.to_i + 4 * 3600
      payload = {
        # compusory fields
        iat: DateTime.now.to_i,
        jti: user.id,
        email: user.lms_email_alias,
        expiresIn: exp
      }
      JWT.encode payload, sso_secret, 'HS256', { typ: 'JWT' }
    end
  end
end
