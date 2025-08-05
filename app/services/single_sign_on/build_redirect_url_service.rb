# frozen_string_literal: true

module SingleSignOn
  # generates the sso redirect url
  class BuildRedirectUrlService < ApplicationService
    attr_accessor :user, :learning_item, :account

    def initialize(user:, learning_item_global_id: nil)
      Rails.logger.info("Initializing BuildRedirectUrlService with user: #{user.id} and learning_item_global_id: #{learning_item_global_id}")
      self.user = user
      self.account = user.account
      self.learning_item = GlobalID::Locator.locate learning_item_global_id
    end

    def call
      case account.lms_type
      when 'three_sixty_learning'
        SingleSignOn::ThreeSixtyLearning::BuildRedirectUrlService.call(user:, learning_item:)
      when 'moodle'
        SingleSignOn::Moodle::BuildRedirectUrlService.call(user:, learning_item:)
      when 'rise_up'
        SingleSignOn::RiseUp::BuildRedirectUrlService.call(user:, learning_item:)
      when 'yunoo'
        SingleSignOn::Yunoo::BuildRedirectUrlService.call(learning_item:)
      when 'canvas_instructure'
        user.lms_data['destination']
      end
    end
  end
end
