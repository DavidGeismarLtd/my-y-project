# frozen_string_literal: true

module SingleSignOn
  # generates the sso redirect url
  module Moodle
    class BuildRedirectUrlService < ApplicationService
      attr_accessor :user, :learning_item, :account

      def initialize(user:, learning_item:)
        self.user = user
        self.account = user.account
        self.learning_item = learning_item
      end

      def call
        case learning_item.class.to_s
        when 'Moodle::Tenant'
          "#{lms_base_url}/?tenantid=#{learning_item.lms_id}&jwttoken=#{token}"
        when 'Moodle::Course'
          encoded_redirect_url = CGI.escape("#{lms_base_url}/course/view.php?id=#{learning_item.lms_id}")
          Rails.logger.info("Building Moodle course redirect URL: #{encoded_redirect_url} token #{token}")
          "#{lms_base_url}/login/index.php?jwttoken=#{token}&redirecturl=#{encoded_redirect_url}"
        else
          "#{lms_base_url}/login/index.php?jwttoken=#{token}"
        end
      end

      private

      def lms_base_url
        account.global_config.moodle_lms_base_url.chomp('/')
      end

      def token
        ::Moodle::JwtService.new(user).token
      end
    end
  end
end

