# frozen_string_literal: true

module SingleSignOn
  # generates the sso redirect url
  class RedirectService < ApplicationService
    attr_accessor :user, :lms_learning_item, :account

    def initialize(user, lms_learning_item_global_id = nil)
      self.user = user
      self.account = user.account
      self.lms_learning_item = GlobalID::Locator.locate lms_learning_item_global_id
    end

    def call
      case account.lms_type
      when 'three_sixty_learning'
        SingleSignOn::ThreeSixtyLearning::RedirectService.call(user, lms_learning_item)
      when 'moodle'
        SingleSignOn::Moodle::RedirectService.call(user, lms_learning_item)
      end
    end
  end
end
