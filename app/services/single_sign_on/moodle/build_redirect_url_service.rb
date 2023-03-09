# frozen_string_literal: true

module SingleSignOn
  # generates the sso redirect url
  module Moodle
    class BuildRedirectUrlService < ApplicationService
      attr_accessor :user, :learning_item, :account

      def initialize(user, learning_item)
        self.user = user
        self.account = user.account
        self.learning_item = learning_item
      end

      def call
        "#{lms_base_url}/login/index.php"
      end

      private

      def lms_base_url
        'https://yunoo.moodlecloud.com'
        # account.global_config.lms_base_url
      end
    end
  end
end
