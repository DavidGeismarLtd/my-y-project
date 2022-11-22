# frozen_string_literal: true

module SingleSignOn
  # generates the sso redirect url
  class RedirectService
    def self.redirect_url(user, lms_learning_item_global_id = nil)
      new(user, lms_learning_item_global_id).url
    end

    def url
      case lms_learning_item.class.to_s
      when 'Session'
        "#{lms_base_url}session/#{lms_learning_item.lms_id}/home?&company=#{lms_company_id}&jwt=#{token}"
      when 'Group'
        "#{lms_base_url}group/#{lms_learning_item.lms_id}?&company=#{lms_company_id}&jwt=#{token}"
      when 'PathSession'
        "#{lms_base_url}paths/#{lms_learning_item.path.lms_id}/home?&company=#{lms_company_id}&jwt=#{token}"
      else
        "#{lms_base_url}search/learningItems?&learningitem=programSessions&learningitem=paths&sortOrder=mostRecent&company=#{lms_company_id}&jwt=#{token}"
      end
    end

    private

    attr_accessor :user, :lms_learning_item

    def initialize(user, lms_learning_item_global_id = nil)
      self.user = user
      self.lms_learning_item = GlobalID::Locator.locate lms_learning_item_global_id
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
      exp = Time.now.to_i + (4 * 3600)
      payload = {
        # compusory fields
        iat: DateTime.now.to_i,
        jti: user.id,
        email: user.lms_email,
        expiresIn: exp
      }
      JWT.encode payload, sso_secret, 'HS256', { typ: 'JWT' }
    end
  end
end
