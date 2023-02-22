# frozen_string_literal: true

module SingleSignOn
  # generates the sso redirect url
  module Moodle
    class RedirectService
      def self.redirect_url(user, lms_learning_item)
        new(user, lms_learning_item).url
      end

      def url
        "#{lms_base_url}/login/index.php"
      end

      private

      attr_accessor :user, :lms_learning_item, :account

      def initialize(user, lms_learning_item)
        self.user = user
        self.account = user.account
        self.lms_learning_item = lms_learning_item
      end

      def lms_base_url
        'https://yunoo.moodlecloud.com'
        # account.global_config.lms_base_url
      end
    end
  end
end
