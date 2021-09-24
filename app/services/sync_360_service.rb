# frozen_string_literal: true

# class responsible for syncing yunoo programs with 360
class Sync360Service
  LMS_RESOURCE_TYPES = [
    Course,
    Skill,
    Group,
    Program,
    Session
  ].freeze

  def self.call(account_id = nil)
    Rails.logger.info 'Starting sync 360 --> yunoo'
    ActiveRecord::Base.transaction do
      sync_resources(account_id)
    end
    Rails.logger.info 'Finished sync 360 --> yunoo'
  end

  def self.sync_resources(account_id)
    LMS_RESOURCE_TYPES.each do |klass|
      resources_360 = klass.import_from_360(account_id)
      klass.destroy_diff if klass == Course
      resources_360.each do |lms_resource|
        klass.create_or_update_from_360(lms_resource)
      end
    end
  end
end
