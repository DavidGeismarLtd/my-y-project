# frozen_string_literal: true

module Lms
  # import/sync methods for groups
  module Resources
    def synchronise_remote_resources_with_transaction!
      ActiveRecord::Base.transaction do
        synchronise_remote_resources!
      end
    end

    def synchronise_remote_resources!
      case lms_type
      when 'moodle'
        LearningManagementSystems::Moodle::SyncService.call(account: self)
      when 'three_sixty_learning'
        LearningManagementSystems::ThreeSixtyLearning::SyncService.call(account: self)
      when 'rise_up'
        LearningManagementSystems::RiseUp::SyncService.call(account: self)
      end
    end
  end
end
