module Moodle
  class JwtService
    def initialize(user)
      @user    = user
      @account = user.account
      @config  = user.account.global_config
      # build RSA key object from encrypted PEM
      @private_key ||= OpenSSL::PKey::RSA.new(@config.moodle_jwt_private_key_pem)
    end

    # Return a signed JWT (RS256)
    def token
      now = Time.now.to_i
      payload = {
        # standard claims
        iss:       @account.full_domain_with_protocol,    # must match Moodle config
        aud:       @config.moodle_lms_base_url,
        sub:       @user.lms_id.to_s,
        iat:       now,
        exp:       now + 4 * 3600,
        # user attributes
        email:     @user.email,
        firstname: @user.first_name,
        lastname:  @user.last_name,
        username:  @user.username.presence || @user.email
      }

      JWT.encode(payload, @private_key, "RS256", typ: "JWT")
    end
  end
end