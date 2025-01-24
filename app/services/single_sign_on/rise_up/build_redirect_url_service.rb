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
        if learning_item
          case learning_item_type
          when 'RiseUp::Training', 'RiseUp::SessionGroup'
            "#{lms_base_url}/Training/view/#{learning_item_id}?jwttoken=#{token}"
          when 'RiseUp::TrainingPath'
            "#{lms_base_url}/Training/trainingpaths?jwttoken=#{token}"
          when 'RiseUp::Group'
            "#{lms_base_url}Homepage"
          end
        else
          "#{lms_base_url}?jwttoken=#{token}"
        end
      end

      private

      def learning_item_type
        learning_item.class.to_s
      end

      def learning_item_id
        return learning_item.training.lms_id if learning_item.is_a?(::RiseUp::SessionGroup)

        learning_item.lms_id
      end

      def lms_base_url
        global_config.rise_up_base_url
      end

      def sso_secret
        global_config.rise_up_sso_secret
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
          firstname: user.first_name,
          lastname: user.last_name,
          username: user.lms_email,
          expiresIn: exp
        }
        JWT.encode payload, sso_secret, 'HS256', { typ: 'JWT' }
      end
    end
  end
end
