module RiseUp
  class JwtService
    attr_accessor :user
    # Generates a JWT token for the user
    def initialize(user)
      self.user = user
    end

    def token
      exp = Time.now.to_i + (4 * 3600)
      payload = {
        # compulsory fields
        iat: Time.now.to_i,
        jti: user.id,
        email: user.lms_email || user.email,
        firstname: user.first_name,
        lastname: user.last_name,
        username: user.username || user.lms_email || user.email,
        expiresIn: exp
      }
      JWT.encode(payload, sso_secret, 'HS256', { typ: 'JWT' })
    end

    private

    def sso_secret
      user.account.global_config.rise_up_sso_secret
    end
  end
end