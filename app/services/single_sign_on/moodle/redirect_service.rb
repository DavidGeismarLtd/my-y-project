# frozen_string_literal: true

module SingleSignOn
  # generates the sso redirect url
  class RedirectService
    def self.redirect_url(user, lms_learning_item)
      new(user, lms_learning_item).url
    end

    def url
      "#{lms_base_url}/login/index.php"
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
  end
end
