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
        ThreeSixtyLearning::RedirectService.new(user, lms_learning_item).url
      when 'moodle'
        Moodle::RedirectService.new(user, lms_learning_item).url
      end
    end
  end
end
