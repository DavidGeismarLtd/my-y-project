# frozen_string_literal: true

module SingleSignOn
  module RiseUp
    # generates the sso redirect url
    class BuildRedirectUrlService < ApplicationService
      attr_accessor :user, :learning_item

      def initialize(user:, learning_item:)
        self.user = user
        self.learning_item = learning_item
      end

      def call
        case learning_item.class.to_s
        when 'RiseUp::Training'
          lms_base_url
        when 'RiseUp::TrainingPath'
          lms_base_url
        when 'RiseUp::Group'
          lms_base_url
        when 'RiseUp::Session'
        else
          lms_base_url
        end
      end

      private

      def lms_base_url
        global_config.rise_up_base_url
      end

      def lms_company_id
        global_config.three_sixty_learning_company_id
      end

      def sso_secret
        global_config.three_sixty_learning_sso_secret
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
end
